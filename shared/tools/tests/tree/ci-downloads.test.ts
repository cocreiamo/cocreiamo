// The downloads CI declares against the generated workflows: the caches each job restores and the jobs a stacked
// pull request runs. Each companion mutates one real workflow of the tree.
import { readdirSync, readFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";

import { fitness } from "../../../core/src/testing.ts";
import { ciDownloads } from "../../../../.github/tools/src/generated/downloads.ts";
import {
    downloadFaults,
    stackedFaults,
    toolsOfLock,
} from "../../src/lib/ci-downloads.ts";
import type { CiTree } from "../../src/lib/ci-downloads.ts";
import { monorepoFiles } from "../../src/lib/practice.ts";

const MONOREPO = resolve(import.meta.dirname, "../../../..");
const WORKFLOWS = join(MONOREPO, ".github", "workflows");
const read = (path: string): string => readFileSync(path, "utf8");

function tree(): CiTree {
    const workflows = new Map(
        readdirSync(WORKFLOWS)
            .filter((name) => name.endsWith(".yml"))
            .toSorted()
            .map((name) => [name, read(join(WORKFLOWS, name))] as const),
    );
    const locks = new Map(
        monorepoFiles(MONOREPO)
            .filter(
                (file) =>
                    (file === "mise.lock" || file.endsWith("/mise.lock")) &&
                    !file.startsWith("third_party/"),
            )
            .map(
                (file) =>
                    [
                        dirname(file),
                        toolsOfLock(file, read(join(MONOREPO, file))),
                    ] as const,
            ),
    );
    return { workflows, locks };
}

/** The tree with one workflow's text replaced by `change` of it; fails when the change matches nothing. */
function mutated(name: string, change: (text: string) => string): CiTree {
    const real = tree();
    const text = real.workflows.get(name) ?? "";
    const changed = change(text);
    if (changed === text)
        throw new Error(`the mutation of ${name} changed nothing`);
    return {
        ...real,
        workflows: new Map([...real.workflows, [name, changed]]),
    };
}

const withoutStep =
    (marker: string) =>
    (text: string): string =>
        text
            .split(/^(?=      - )/m)
            .filter((step) => !step.includes(marker))
            .join("");

fitness("everyJobThatInstallsAToolRestoresTheCacheOfItsDownloads", {
    check: (input: CiTree) => downloadFaults(input, ciDownloads),
    conforming: tree(),
    violating: {
        input: mutated(
            "check.yml",
            withoutStep("id: tflint-rulesets-restore\n"),
        ),
        violations: [
            "check.yml: job check installs tflint and does not restore the cache of tflint-rulesets (infrastructure/.cache/tflint-plugins); add the restore of #Downloads of .github/pipeline/downloads.cue to the job",
        ],
    },
});

fitness("aStackedPullRequestRunsOnlyTheChecksOfWhatItTouches", {
    check: (input: CiTree) => stackedFaults(input.workflows, ciDownloads),
    conforming: tree(),
    violating: {
        input: mutated("codeql.yml", (text) =>
            text.replace(
                "  pull_request:\n    branches:\n      - main\n",
                "  pull_request: {}\n",
            ),
        ),
        violations: [
            "codeql.yml: job languages runs for a pull request stacked on another branch; give it the condition fullRun, take pull requests only into the default branch (intoDefaultBranch), or declare it in `stacked` of .github/pipeline/downloads.cue",
            "codeql.yml: job analyze runs for a pull request stacked on another branch; give it the condition fullRun, take pull requests only into the default branch (intoDefaultBranch), or declare it in `stacked` of .github/pipeline/downloads.cue",
        ],
    },
});
