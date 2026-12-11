import { readFileSync } from "node:fs";
import { join, resolve } from "node:path";

import { expect } from "vitest";

import { pair } from "../helpers/pair.ts";
import { verifies } from "../../../core/src/testing.ts";
import {
    byHandDue,
    deadlinesDue,
    loadConfig,
    registerFaults,
    yamlList,
} from "../../src/lib/due.ts";
import { recordsFaults, readRecords } from "../../../core/src/work.ts";

const root = resolve(import.meta.dirname, "../../../..");
const workflow = (): string =>
    readFileSync(join(root, ".github/workflows/due.yml"), "utf8");

/** What the pull request commits: the records and the day of the flow series, nothing else. */
const COMMITTED = ["work", "architecture/metrics/flow.csv"];

/** The paths of `add-paths:`, written inline or as a block. */
function addPaths(text: string): string[] {
    const inline = /^\s*add-paths: ([^|\n][^\n]*)$/m.exec(text)?.[1];
    if (inline !== undefined)
        return inline
            .split(",")
            .map((p) => p.trim())
            .filter((p) => p !== "");
    const block =
        /^(\s*)add-paths: \|\n((?:\1\s+\S[^\n]*\n)+)/m.exec(text)?.[2] ?? "";
    return block
        .split("\n")
        .map((p) => p.trim())
        .filter((p) => p !== "");
}

/** The faults of the workflow: text analysis, so that no parser is needed. */
function workflowFaults(text: string): string[] {
    const faults: string[] = [];
    if (!text.includes("actions/create-github-app-token@"))
        faults.push("the pull request is not opened with the token of an App");
    if (text.includes("git push") || text.includes("git commit"))
        faults.push(
            "a commit made on the runner is not signed: use the action",
        );
    if (text.includes("gh api"))
        faults.push("the platform's API is called by hand");
    if (text.split("peter-evans/create-pull-request@").length - 1 !== 1)
        faults.push("not exactly one place that opens a pull request");
    else if (!/create-pull-request@[0-9a-f]{40} # v\d/.test(text))
        faults.push("the action is not pinned by its commit with the version");
    if (!text.includes("sign-commits: true"))
        faults.push("the commit is not signed");
    if (
        text.includes("gh pr create") ||
        text.includes("gh pr edit") ||
        text.includes("gh issue")
    )
        faults.push("a pull request is made outside the action");
    const committed = addPaths(text);
    if (committed.join(" ") !== COMMITTED.join(" "))
        faults.push(
            `the files committed are not exactly ${COMMITTED.join(" and ")}: ${committed.join(", ") || "none"}`,
        );
    if (!text.includes("branch: due/scan\n"))
        faults.push("the pull request does not keep one fixed branch");
    if (text.includes("gh pr comment"))
        faults.push("it makes noise outside the one pull request");
    return faults;
}

function scheduleFaults(text: string): string[] {
    const faults: string[] = [];
    if (!/^ {2}schedule:\n {4}- cron: "?\d+ \d+ \* \* \*"?$/m.test(text))
        faults.push("no daily schedule");
    if (!text.includes("workflow_dispatch:"))
        faults.push("it cannot be started by hand");
    if (!/^defaults:\n {2}run:\n {4}shell: bash$/m.test(text))
        faults.push("its steps do not run bash with pipefail");
    if (/^#.*\bDISABLED\b/m.test(text.split("\n").slice(0, 30).join("\n")))
        faults.push("it is still marked disabled");
    return faults;
}

verifies(
    "dueScanWorkflowOpensOnePullRequestOnlyWhenRecordsAreWritten",
    () => {
        expect(workflowFaults(workflow())).toEqual([]);
    },
    () => {
        const good = workflow();
        expect(workflowFaults(good)).toEqual([]);
        for (const bad of [
            good.replaceAll("actions/create-github-app-token@", "x/y@"),
            `${good}\n gh api repos/x/git/refs\n`,
            good.replaceAll("sign-commits: true", "sign-commits: false"),
            `${good}\n gh pr create\n`,
            good.replaceAll("branch: due/scan\n", "branch: x\n"),
            good.replace(/add-paths: \|\n(\s+)work\n/, "add-paths: |\n$1.\n"),
            good.replace(/(add-paths: \|\n(\s+)work\n)/, "$1$2shared\n"),
            good.replace(/(create-pull-request@)[0-9a-f]{40}/, "$1v8"),
        ])
            expect(workflowFaults(bad).length).toBeGreaterThan(0);
    },
);

pair(
    "test_due_scan_workflow_runs_every_day",
    () => {
        expect(scheduleFaults(workflow())).toEqual([]);
    },
    () => {
        const good = workflow();
        for (const bad of [
            good.replace(/- cron: "?41 5 \* \* \*"?/, "- cron: weekly"),
            good.replace("  schedule:", "  push:"),
            `# DISABLED in the import\n${good}`,
        ])
            expect(scheduleFaults(bad).length).toBeGreaterThan(0);
    },
);

pair(
    "test_due_scan_reads_the_register_of_the_platform_folder",
    () => {
        const config = loadConfig(root, "due.toml");
        const file = config.deadlines?.file ?? "";
        const register = readFileSync(join(root, file), "utf8");
        expect(registerFaults(root, config)).toEqual([]);
        expect(
            deadlinesDue(register, "x").length,
            "the register holds deadlines",
        ).toBeGreaterThan(0);
        expect(recordsFaults(readRecords(root))).toEqual([]);
    },
    () => {
        expect(
            registerFaults(join(root, "work"), {
                deadlines: { file: "nothing.yaml" },
            }),
        ).toEqual([]);
    },
);

pair(
    "test_due_scan_reads_the_inventory_of_the_platform_folder",
    () => {
        const config = loadConfig(root, "due.toml");
        const file = config["configured-by-hand"]?.file ?? "";
        const register = readFileSync(join(root, file), "utf8");
        expect(file).not.toBe("");
        expect(registerFaults(root, config)).toEqual([]);
        expect(
            byHandDue(register, "x").length,
            "every entry that has a next_check is read",
        ).toBe(yamlList(register).filter((e) => "next_check" in e).length);
        expect(byHandDue(register, "x").length).toBeGreaterThan(0);
    },
    () => {
        expect(
            registerFaults(join(root, "work"), {
                "configured-by-hand": { file: "nothing.yaml" },
            }),
        ).toEqual([]);
    },
);
