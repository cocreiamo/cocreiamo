// The units as written (see src/repository/units.ts).
import { existsSync } from "node:fs";
import { dirname, join, relative } from "node:path";

import { expect, test } from "vitest";

import { fitness } from "../../../../shared/core/src/testing.ts";
import {
    declaresAnything,
    SKIPPED_TESTS_NOW,
    skippedTests,
    undeclared,
    untestedUnits,
    type UnitShape,
} from "../../src/repository/units.ts";
import { rejects, specOf } from "../support.ts";
import { filesUnder, INFRASTRUCTURE, read } from "../tree/support.ts";

// Every unit with resources has tests.
const cellDirectories = new Set(
    filesUnder(join(INFRASTRUCTURE, "cells"))
        .filter((f) => f.endsWith("/terragrunt.hcl"))
        .map((f) => dirname(f)),
);
const shapes: UnitShape[] = filesUnder(INFRASTRUCTURE)
    .filter(
        (f) => f.endsWith("/terragrunt.hcl") && dirname(f) !== INFRASTRUCTURE,
    )
    .map((f) => {
        const unit = dirname(f);
        const files = filesUnder(unit, [
            ".cache",
            "node_modules",
            "modules",
        ]).filter((g) => dirname(g) === unit);
        return {
            name: relative(INFRASTRUCTURE, unit),
            isCell: cellDirectories.has(unit),
            tfTexts: files.filter((g) => g.endsWith(".tf")).map(read),
            hasTests: filesUnder(join(unit, "tests")).some((g) =>
                g.endsWith(".tftest.hcl"),
            ),
        };
    });

fitness("everyUnitWithResourcesHasTests", {
    check: untestedUnits,
    conforming: shapes,
    violating: {
        input: [
            {
                name: "newunit",
                isCell: false,
                tfTexts: ['resource "a" "b" {}\n'],
                hasTests: false,
            },
        ],
        violations: ["newunit"],
    },
});

test("a unit that only forgets what a cell holds declares nothing, and the module the cells wire is tested", () => {
    expect(declaresAnything(["removed {\n  from = a.b\n}\n"])).toBe(false);
    expect(
        filesUnder(join(INFRASTRUCTURE, "modules", "cell", "tests")).some((f) =>
            f.endsWith(".tftest.hcl"),
        ),
    ).toBe(true);
});

// The skipped tests do not grow.
const testTexts = (): string[] =>
    filesUnder(join(INFRASTRUCTURE, "tools", "tests"))
        .filter((f) => f.endsWith(".test.ts"))
        .map(read);
fitness("theSkippedTestsDoNotGrow", {
    check: (texts: readonly string[]) =>
        skippedTests(texts) <= SKIPPED_TESTS_NOW
            ? []
            : [
                  "a test was skipped that is not one of those waiting for the pipeline to be rebound",
              ],
    conforming: testTexts(),
    violating: {
        input: [`test.skip("a", () => {});\n`.repeat(SKIPPED_TESTS_NOW + 1)],
        violations: [
            "a test was skipped that is not one of those waiting for the pipeline to be rebound",
        ],
    },
});

// The graph of the units is written.
const hcls = (): string[] =>
    filesUnder(INFRASTRUCTURE)
        .filter(
            (f) =>
                /\/(?:cells\/(?:clients\/)?)?[^/]+\/terragrunt\.hcl$/.test(f) &&
                !f.includes("/.cache/"),
        )
        .filter((f) => existsSync(f))
        .map(read);
const reads =
    'x = yamldecode(sops_decrypt_file("${get_terragrunt_dir()}/../dns/inputs.enc.yaml"))';
const declared = 'dependency "dns" {\n  config_path = "../dns"\n}\n';
const graph = specOf({
    check: (texts: readonly string[]) => texts.flatMap(undeclared),
    conforming: [...hcls(), reads + declared],
    violating: [
        { input: [reads], violations: ["dns"] },
        {
            input: [`${reads}dependencies {\n  paths = ["../dns"]\n}`],
            violations: ["dns"],
        },
    ],
});
fitness("aUnitThatReadsAnotherUnitsFileDeclaresADependency", {
    check: graph.check,
    conforming: graph.conforming,
    violating: { input: [reads], violations: ["dns"] },
});
test(
    "a unit that declares its dependencies by paths still reads the file of another unit",
    rejects(graph),
);
