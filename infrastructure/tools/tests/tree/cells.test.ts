// What a cell is (ADR-0022): the one template plus its inputs, reading nothing of another unit.
// The inputs are read as sops leaves them: the keys in clear and the values encrypted. Nothing here decrypts a file.
import { readdirSync } from "node:fs";
import { dirname, join, relative } from "node:path";

import { fitness } from "../../../../shared/core/src/testing.ts";
import { parseYamlText } from "../../../../shared/core/src/index.ts";
import {
    CONTRACT_KEYS,
    cellModuleFaults,
    codenameOfKey,
    dependsOnAnotherCell,
    inputOffenders,
    keysInMoreThanOne,
    readsAPeer,
} from "../../src/repository/units.ts";
import { holds, rejects, specOf } from "../support.ts";
import { filesUnder, INFRASTRUCTURE, inFolder, read } from "./support.ts";
import { test } from "vitest";

const CELLS = join(INFRASTRUCTURE, "cells");
const TEMPLATE = read(join(CELLS, "template.hcl"));
const cells = filesUnder(CELLS)
    .filter((f) => f.endsWith("/terragrunt.hcl"))
    .map((f) => dirname(f));
const nameOf = (cell: string): string => cell.split("/").at(-1) ?? "";

interface Cell {
    readonly name: string;
    readonly hcl: string;
    readonly entries: readonly string[];
    readonly inputs: Record<string, unknown> | undefined;
}
const cellsRead = (): Cell[] =>
    cells.map((cell) => ({
        name: nameOf(cell),
        hcl: read(join(cell, "terragrunt.hcl")),
        entries: readdirSync(cell),
        inputs: readdirSync(cell).includes("inputs.enc.yaml")
            ? (parseYamlText(
                  "inputs",
                  read(join(cell, "inputs.enc.yaml")),
              ) as Record<string, unknown>)
            : undefined,
    }));
const all = cellsRead();
const withOne = (change: (cell: Cell) => Cell): Cell[] => [
    change(all[0] as Cell),
    ...all.slice(1),
];

// The cells exist.
const exist = specOf({
    check: (found: readonly Cell[]) =>
        found.length >= 7 ? [] : ["fewer than seven cells"],
    conforming: all,
    violating: [
        { input: [] as Cell[], violations: ["fewer than seven cells"] },
    ],
});
test("test_the_cells_exist", holds(exist));
test("test_the_cells_exist_detects_violation", rejects(exist));

// A cell is the template plus its inputs.
fitness("aCellIsTheTemplatePlusItsInputs", {
    check: (found: readonly Cell[]) =>
        found.flatMap((cell) => [
            ...(cell.hcl === TEMPLATE
                ? []
                : [
                      `${cell.name}: a tenant's difference is an input, never a variant of the cell's file`,
                  ]),
            ...(cell.entries.every((e) =>
                ["terragrunt.hcl", "inputs.enc.yaml"].includes(e),
            )
                ? []
                : [
                      `${cell.name}: a cell is its file of the template and its inputs, nothing else`,
                  ]),
        ]),
    conforming: all,
    violating: {
        input: withOne((cell) => ({ ...cell, hcl: `${TEMPLATE}# one more\n` })),
        violations: [
            `${all[0]?.name ?? ""}: a tenant's difference is an input, never a variant of the cell's file`,
        ],
    },
});

// Every cell has its inputs.
const hasInputs = specOf({
    check: (found: readonly Cell[]) =>
        found
            .filter((c) => c.inputs === undefined)
            .map(
                (c) =>
                    `${c.name}: run \`mise run cells:generate-inputs\` and commit the inputs of the cells`,
            ),
    conforming: all,
    violating: [
        {
            input: withOne((cell) => ({ ...cell, inputs: undefined })),
            violations: [
                `${all[0]?.name ?? ""}: run \`mise run cells:generate-inputs\` and commit the inputs of the cells`,
            ],
        },
    ],
});
test("test_every_cell_has_its_inputs", holds(hasInputs));
test("test_every_cell_has_its_inputs_detects_violation", rejects(hasInputs));

// A cell reads only the platform contract.
const own =
    'inputs = yamldecode(sops_decrypt_file("${get_terragrunt_dir()}/inputs.enc.yaml"))';
fitness("aCellReadsOnlyThePlatformContract", {
    check: (texts: readonly string[]) =>
        texts.filter(readsAPeer).map(() => "a cell reads another unit"),
    conforming: [...all.map((c) => c.hcl), own],
    violating: {
        input: [
            'x = sops_decrypt_file("${get_terragrunt_dir()}/../dns/inputs.enc.yaml")',
        ],
        violations: ["a cell reads another unit"],
    },
});
test("a cell reads a peer by a dependency, by dependencies or by another state", () => {
    for (const text of [
        'dependency "other" {\n  config_path = "../b"\n}',
        'dependencies {\n  paths = ["../b"]\n}',
        'data "terraform_remote_state" "x" {}',
    ]) {
        if (!readsAPeer(text)) throw new Error(text);
    }
});

// The module of a cell takes nothing but the contract.
const moduleFiles = (): Record<string, string> =>
    Object.fromEntries(
        filesUnder(join(INFRASTRUCTURE, "modules", "cell"))
            .filter((f) => f.endsWith(".tf"))
            .map((f) => [relative(INFRASTRUCTURE, f), read(f)]),
    );
const modules = specOf({
    check: cellModuleFaults,
    conforming: moduleFiles(),
    violating: [
        {
            input: { "x.tf": 'module "x" {\n  source = "../other"\n}' },
            violations: ["x.tf: takes more than the contract"],
        },
        {
            input: { "y.tf": 'data "terraform_remote_state" "s" {}' },
            violations: ["y.tf: reads another state"],
        },
    ],
});
test(
    "test_the_module_of_a_cell_takes_nothing_but_the_contract",
    holds(modules),
);
test(
    "test_the_module_of_a_cell_takes_nothing_but_the_contract_detects_violation",
    rejects(modules),
);

// A tenant's resources are in exactly one cell.
const keysOf = (cell: Cell, section: string): string[] =>
    Object.keys(
        ((cell.inputs ?? {})[section] ?? {}) as Record<string, unknown>,
    );
fitness("aTenantsResourcesAreInExactlyOneCell", {
    check: (byCell: Record<string, string[]>) => [
        ...Object.entries(byCell).flatMap(([cell, keys]) =>
            keys
                .filter((k) => codenameOfKey(k) !== cell)
                .map((k) => `${k}: not the codename of ${cell}`),
        ),
        ...keysInMoreThanOne(byCell),
    ],
    conforming: Object.fromEntries(
        all
            .filter((c) => c.inputs !== undefined)
            .map((c) => [
                c.name,
                ["zones", "sites"].flatMap((s) => keysOf(c, s)),
            ]),
    ),
    violating: {
        input: { "a-b": ["a-b-0"], "c-d": ["a-b-0"] },
        violations: ["a-b-0: not the codename of c-d", "a-b-0"],
    },
});

// The contract file.
const contract = specOf({
    check: (keys: string[]) =>
        keys.toSorted().join() === CONTRACT_KEYS.join()
            ? []
            : ["the contract has other keys than the module reads"],
    conforming: Object.keys(
        JSON.parse(
            inFolder("modules/platform-contract/contract.json"),
        ) as object,
    ),
    violating: [
        {
            input: ["account_id", "folder"],
            violations: ["the contract has other keys than the module reads"],
        },
    ],
});
test("test_the_contract_file_has_the_keys_the_module_reads", holds(contract));
test(
    "test_the_contract_file_has_the_keys_the_module_reads_detects_violation",
    rejects(contract),
);

// No unit reads the inputs of another.
const hcls = (): Record<string, string> =>
    Object.fromEntries(
        filesUnder(INFRASTRUCTURE)
            .filter((f) => f.endsWith("/terragrunt.hcl"))
            .map((f) => [nameOf(dirname(f)), read(f)]),
    );
const noReads = specOf({
    check: (units: Record<string, string>) =>
        inputOffenders(units).map(([unit, path]) => `${unit}: ${path}`),
    conforming: hcls(),
    violating: [
        {
            input: {
                x: 'x = sops_decrypt_file("${get_terragrunt_dir()}/../dns/a.yaml")',
            },
            violations: ["x: ${get_terragrunt_dir()}/../dns/a.yaml"],
        },
    ],
});
test("test_no_unit_reads_the_inputs_of_another", holds(noReads));
test(
    "test_no_unit_reads_the_inputs_of_another_detects_violation",
    rejects(noReads),
);

// No cell depends on another cell.
fitness("noCellDependsOnAnotherCell", {
    check: (found: readonly Cell[]) =>
        found
            .filter((c) =>
                dependsOnAnotherCell(
                    c.name,
                    c.hcl,
                    found.map((o) => o.name),
                ),
            )
            .map((c) => `${c.name}: depends on another cell`),
    conforming: all,
    violating: {
        input: withOne((cell) => ({
            ...cell,
            hcl: 'dependency "x" {\n  config_path = "../b"\n}',
        })),
        violations: [`${all[0]?.name ?? ""}: depends on another cell`],
    },
});
