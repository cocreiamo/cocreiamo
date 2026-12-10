// What the code of the platform must declare, read from the repository (requirements of the model).
import { mkdtempSync, readdirSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

import { expect, test } from "vitest";

import { fitness } from "../../../../shared/core/src/testing.ts";
import {
    inventory,
    outputs,
    readIn,
    stale,
} from "../../src/generate/outputs.ts";
import {
    handedRepositories,
    inventoryFaults,
    mapFaults,
    protectedRepositories,
    readChart,
    unitsOf,
} from "../../src/generate/architecture-map.ts";
import {
    coversFolder,
    createdRepositoryFaults,
    issueFaults,
    licenceFaults,
    mergeSettingFaults,
    PROTECTED,
    procedureFaults,
    removableFaults,
    type Annotation,
    type RenovateGlobal,
} from "../../src/repository/platform.ts";
import { reuseLint } from "../../../../shared/tools/tests/helpers/reuse.ts";
import { holds, rejects, specOf } from "../support.ts";
import {
    filesUnder,
    INFRASTRUCTURE,
    inFolder,
    MONOREPO,
    read,
    run,
    throwaway,
    toml,
    unitTexts,
} from "./support.ts";

// ---- The state store and the keys cannot be removed ----
const files = unitTexts();
const mark = /^\s*prevent_destroy\s*=\s*true$/gm;
const holder = (needle: string): string =>
    Object.entries(files).find(([, text]) => text.includes(needle))?.[0] ?? "";
const unmarked = (kind: string): Record<string, string> => {
    const name = holder(`resource "${kind}"`);
    return { ...files, [name]: (files[name] ?? "").replace(mark, "") };
};
const lien = holder("google_resource_manager_lien");

const removable = specOf({
    check: removableFaults,
    conforming: files,
    violating: [
        ...PROTECTED.map((kind) => ({
            input: unmarked(kind),
            violations: "any" as const,
        })),
        {
            input: {
                ...files,
                [lien]: (files[lien] ?? "").replace(
                    "resourcemanager.projects.delete",
                    "x",
                ),
            },
            violations: ["no lien forbids deleting the project"],
        },
        {
            input: Object.fromEntries(
                Object.entries(files).filter(([k]) => k !== lien),
            ),
            violations: "any" as const,
        },
    ],
});
test("test_state_store_and_keys_not_removable", holds(removable));
test(
    "test_state_store_and_keys_not_removable_detects_violation",
    rejects(removable),
);

// ---- The procedures are written ----
const runbooks = Object.fromEntries(
    readdirSync(join(INFRASTRUCTURE, "docs", "runbooks"))
        .filter((f) => f.endsWith(".md"))
        .map((f) => [f, inFolder(`docs/runbooks/${f}`)]),
);

/** The tasks of this folder: mise names a task of a monorepo `//<folder>:<task>`. */
function tasks(): Set<string> {
    const listed = JSON.parse(run("mise", ["tasks", "--json"]).output) as {
        name: string;
    }[];
    const names = new Set<string>();
    for (const { name } of listed) {
        if (name.startsWith("//")) {
            const [folder = "", ...rest] = name.slice(2).split(":");
            if (folder !== "infrastructure") continue;
            names.add(rest.join(":"));
        } else names.add(name);
    }
    return names;
}
const known = tasks();
const procedures = specOf({
    check: (input: { runbooks: Record<string, string>; tasks: Set<string> }) =>
        procedureFaults(input.runbooks, input.tasks),
    conforming: { runbooks, tasks: known },
    violating: [
        {
            input: {
                runbooks: Object.fromEntries(
                    Object.entries(runbooks).filter(([k]) => k !== "state.md"),
                ),
                tasks: known,
            },
            violations: ["state.md does not mention mise run pipeline:plan"],
        },
        {
            input: {
                runbooks: { ...runbooks, "secrets.md": "ask the maintainer\n" },
                tasks: known,
            },
            violations: "any" as const,
        },
        {
            input: {
                runbooks: { ...runbooks, "new.md": "mise run no-such-task\n" },
                tasks: known,
            },
            violations: ["new.md: no task no-such-task"],
        },
        {
            input: {
                runbooks,
                tasks: new Set([...known].filter((t) => t !== "bootstrap")),
            },
            violations: "any" as const,
        },
    ],
});
test("test_procedures_written", holds(procedures));
test("test_procedures_written_detects_violation", rejects(procedures));

// ---- The map of the platform ----
const chart = readChart(INFRASTRUCTURE);
const units = unitsOf(INFRASTRUCTURE);
const repositories = protectedRepositories(INFRASTRUCTURE);
const handed = handedRepositories(INFRASTRUCTURE);
const map = specOf({
    check: (input: {
        chart: typeof chart;
        units: string[];
        repositories: string[];
        handed: string[];
    }) => mapFaults(input.chart, input.units, input.repositories, input.handed),
    conforming: { chart, units, repositories, handed },
    violating: [
        {
            input: {
                chart,
                units: [...units, "a-new-unit"],
                repositories,
                handed,
            },
            violations: ["unit a-new-unit is not on the map"],
        },
        {
            input: {
                chart,
                units,
                repositories: [...repositories, "a-new-repository"],
                handed,
            },
            violations: ["repository a-new-repository is not on the map"],
        },
        {
            input: {
                chart,
                units,
                repositories,
                handed: [...handed, "a-new-repository"],
            },
            violations: [
                "the key handed to a-new-repository is not on the map",
            ],
        },
        {
            input: {
                chart: {
                    ...chart,
                    edges: [
                        ...chart.edges,
                        {
                            from: "repo:infrastructure",
                            to: "repo:nowhere",
                            what: "x",
                        },
                    ],
                },
                units,
                repositories,
                handed,
            },
            violations: ["an edge names repo:nowhere, which is no node"],
        },
    ],
});
test("test_map_of_the_platform_complete", holds(map));
test("test_map_of_the_platform_complete_detects_violation", rejects(map));

// ---- The inventory of production ----
fitness("inventoryOfProductionIsGenerated", {
    check: inventoryFaults,
    conforming: chart,
    violating: {
        input: { ...chart, accounts: {} },
        violations: ["architecture.toml lists no accounts"],
    },
});

test("the inventory is printed where it is read and never held as a file", () => {
    const text = inventory(INFRASTRUCTURE);
    expect(text).toContain("## Accounts");
    expect(text).toContain("## Artefacts");
    expect(Object.keys(outputs(INFRASTRUCTURE))).not.toContain(
        "docs/inventory.md",
    );
    expect(
        filesUnder(INFRASTRUCTURE).includes(
            join(INFRASTRUCTURE, "docs", "inventory.md"),
        ),
    ).toBe(false);
    expect(inventoryFaults({ ...chart, artefacts: {} })).toEqual([
        "architecture.toml lists no artefacts",
    ]);
    expect(inventoryFaults({ ...chart, accounts: { a: "too short" } })).toEqual(
        ["accounts: a has fewer than four words"],
    );
    expect(
        inventoryFaults({ ...chart, nodes: { "person:a": "A person" } }),
    ).toEqual(["architecture.toml lists no component"]);
});

// ---- Merge settings: a merged branch is deleted, auto-merge is allowed ----
type Settings = Record<string, Record<string, unknown>>;
const declared = JSON.parse(inFolder("repositories.json")) as Settings;
const firstRepository = Object.keys(declared)[0] ?? "";

/** The settings of the repositories turned off in the first one: what the check must report. */
const merge = (setting: string) => ({
    check: (settings: Settings) => [
        ...(Object.keys(settings).length > 0
            ? []
            : ["no repository is declared"]),
        ...mergeSettingFaults(settings, setting),
    ],
    conforming: declared,
    violating: {
        input: {
            ...declared,
            [firstRepository]: {
                ...declared[firstRepository],
                [setting]: false,
            },
        },
        violations: [`${firstRepository}: ${setting} is not true`],
    },
});

fitness(
    "theBranchOfAMergedPullRequestIsDeleted",
    merge("delete_branch_on_merge"),
);
fitness("autoMergeIsAllowedOnEveryRepository", merge("allow_auto_merge"));

// ---- The repository keeps no issues ----
const workflowsDirectory = join(MONOREPO, ".github", "workflows");
const issueTexts = (): Record<string, string> => ({
    ...Object.fromEntries(
        readdirSync(workflowsDirectory)
            .filter((f) => f.endsWith(".yml"))
            .map((f) => [
                `.github/workflows/${f}`,
                read(join(workflowsDirectory, f)),
            ]),
    ),
    ...Object.fromEntries(
        // The check itself states the patterns it looks for; the rest of the commands are what it reads.
        filesUnder(join(INFRASTRUCTURE, "tools", "src"))
            .filter((f) => !f.includes("/src/repository/"))
            .map((f) => [f.slice(INFRASTRUCTURE.length + 1), read(f)]),
    ),
});
const noIssues = {
    settings: declared["cocreiamo"] ?? {},
    texts: issueTexts(),
    renovate: JSON.parse(
        read(join(MONOREPO, ".github", "renovate-global.json")),
    ) as RenovateGlobal,
};
const issues = specOf({
    check: (i: typeof noIssues) => issueFaults(i.settings, i.texts, i.renovate),
    conforming: noIssues,
    violating: [
        {
            input: {
                ...noIssues,
                settings: { ...noIssues.settings, has_issues: true },
            },
            violations: ["the declared settings do not turn issues off"],
        },
        {
            input: { ...noIssues, settings: {} },
            violations: ["the declared settings do not turn issues off"],
        },
        {
            input: {
                ...noIssues,
                texts: {
                    ...noIssues.texts,
                    "w.yml": "permissions:\n  issues: write\n",
                },
            },
            violations: ["w.yml: uses issues"],
        },
        {
            input: {
                ...noIssues,
                texts: {
                    ...noIssues.texts,
                    "w.yml": "permission-issues: write\n",
                },
            },
            violations: ["w.yml: uses issues"],
        },
        {
            input: {
                ...noIssues,
                texts: {
                    ...noIssues.texts,
                    "w.yml": "permission-issues: admin\n",
                },
            },
            violations: ["w.yml: uses issues"],
        },
        {
            input: {
                ...noIssues,
                texts: { ...noIssues.texts, t: "gh issue create --title x\n" },
            },
            violations: ["t: uses issues"],
        },
        {
            input: {
                ...noIssues,
                renovate: { ...noIssues.renovate, dependencyDashboard: true },
            },
            violations: ["the dependency dashboard is not off"],
        },
        {
            input: { ...noIssues, renovate: { dependencyDashboard: false } },
            violations: [
                "the dependency dashboard is not forced off for every repository",
            ],
        },
    ],
});
fitness("theRepositoryKeepsNoIssues", {
    check: issues.check,
    conforming: noIssues,
    violating: {
        input: { ...noIssues, settings: {} },
        violations: ["the declared settings do not turn issues off"],
    },
});
test(
    "the repository keeps no issues: every wrong case is reported",
    rejects(issues),
);
test("reading an issue is not using one", () => {
    expect(
        issueFaults(
            noIssues.settings,
            { ...noIssues.texts, "w.yml": "permission-issues: read\n" },
            noIssues.renovate,
        ),
    ).toEqual([]);
});

// ---- The repository is licensed under AGPL-3.0-or-later ----
const annotations = (toml(join(MONOREPO, "REUSE.toml"))["annotations"] ??
    []) as Annotation[];
const licences = new Set(readdirSync(join(MONOREPO, "LICENSES")));
const licenced = specOf({
    check: (i: { annotations: Annotation[]; licences: Set<string> }) =>
        licenceFaults(i.annotations, i.licences),
    conforming: { annotations, licences },
    violating: [
        {
            input: {
                annotations: annotations.map((a) =>
                    coversFolder(a)
                        ? { ...a, "SPDX-License-Identifier": "Apache-2.0" }
                        : a,
                ),
                licences,
            },
            violations: ["the default licence is not AGPL-3.0-or-later"],
        },
        {
            input: {
                annotations,
                licences: new Set(
                    [...licences].filter((f) => f !== "AGPL-3.0-or-later.txt"),
                ),
            },
            violations: ["LICENSES/AGPL-3.0-or-later.txt is missing"],
        },
        {
            input: {
                annotations: annotations.filter((a) => !coversFolder(a)),
                licences,
            },
            violations: ["no single annotation covers every file"],
        },
    ],
});
test("test_the_repository_is_licensed_under_agpl_3_0_only", holds(licenced));
test(
    "test_the_repository_is_licensed_under_agpl_3_0_only_detects_violation",
    rejects(licenced),
);

// ---- The repositories the code creates ----
const created = {
    settings: declared,
    nodes: (toml(join(INFRASTRUCTURE, "architecture.toml"))["nodes"] ??
        {}) as Record<string, unknown>,
    updates: read(join(workflowsDirectory, "updates.yml")),
    creation: inFolder("source-control/repositories.tf"),
};
const monorepo = specOf({
    check: (i: typeof created) =>
        createdRepositoryFaults(
            "cocreiamo",
            i.settings,
            i.nodes,
            i.updates,
            i.creation,
        ),
    conforming: created,
    violating: [
        {
            input: {
                settings: {},
                nodes: {},
                updates: "repositories: a,b",
                creation: "",
            },
            violations: [
                "no merge settings",
                "not in architecture.toml",
                "not in the updates repositories",
                "not created empty by source-control/repositories.tf",
                "its creation may be destroyed by a plan",
            ],
        },
    ],
});
test("test_the_monorepo_is_declared_everywhere", holds(monorepo));
test(
    "test_the_monorepo_is_declared_everywhere_detects_violation",
    rejects(monorepo),
);

// ---- Every file is licensed ----
test("test_every_file_licensed", () => {
    const result = reuseLint(MONOREPO);
    expect(result.status, result.stdout + result.stderr).toBe(0);
});
test("test_every_file_licensed_detects_violation", () => {
    const directory = mkdtempSync(join(tmpdir(), "reuse-"));
    throwaway(directory);
    writeFileSync(
        join(directory, "unlicensed.txt"),
        "no licence is stated for this file\n",
    );
    const result = reuseLint(directory, [], ["--root", directory]);
    expect(result.status).not.toBe(0);
    expect(result.stdout).toContain("unlicensed.txt");
    rmSync(directory, { recursive: true, force: true });
});

// ---- Generated files are current ----
const wanted = outputs(INFRASTRUCTURE);
const readFile = readIn(INFRASTRUCTURE);
const generatedFirst = Object.keys(wanted)[0] ?? "";
const current = specOf({
    check: (generated: Record<string, string>) => stale(generated, readFile),
    conforming: wanted,
    violating: [
        {
            input: {
                ...wanted,
                [generatedFirst]: `${wanted[generatedFirst] ?? ""}x`,
            },
            violations: [generatedFirst],
        },
    ],
});
test("test_generated_files_current", holds(current));
test("test_generated_files_current_detects_violation", () => {
    expect(stale(wanted, () => undefined)).toEqual(Object.keys(wanted));
    expect(
        stale(
            { ...wanted, [generatedFirst]: `${wanted[generatedFirst] ?? ""}x` },
            readFile,
        ),
    ).toEqual([generatedFirst]);
});
