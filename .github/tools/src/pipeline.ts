// The small questions the pipeline's workflows ask of the files a step left: whether a handover changed,
// whether a summary was written, and what to say of it.
import { commandRunner } from "../../../shared/core/src/process.ts";
import { readFileSync, statSync } from "node:fs";

import { FileError, capture, stream } from "../../../shared/core/src/index.ts";

import { outputLine, writeSummary } from "./output.ts";

/** Whether a file exists and is not empty (`test -s`). */
export function isNotEmpty(file: string): boolean {
    try {
        return statSync(file).size > 0;
    } catch {
        return false;
    }
}

export function summaryFoundOutput(file: string): string {
    return outputLine("found", isNotEmpty(file) ? "true" : "false");
}

/** The paths a change of which hands a token over or changes what it may do (infrastructure/secrets). */
export const handoverPaths = [
    "secrets/handovers",
    "secrets/token-permissions",
    "secrets/apply",
] as const;

/** `changed=true` when the commit changes any of the paths; nothing when it does not (the output is absent, not false). */
export function handoverChangedOutput(
    directory: string,
    paths: readonly string[] = handoverPaths,
): string {
    const result = commandRunner.run(
        "git",
        ["diff", "--quiet", "HEAD~1", "--", ...paths],
        { cwd: directory },
    );
    if (result.status === 0) return "";
    if (result.status === 1) return outputLine("changed", "true");
    throw new Error(
        `git diff failed with ${String(result.status ?? result.error?.message)}`,
    );
}

export function appendSummary(file: string): void {
    if (isNotEmpty(file)) writeSummary(readFileSync(file, "utf8"));
}

/** The comment of the plan on its pull request, edited when there is already one of this run's author. */
export function commentPlan(
    pullRequest: string,
    repository: string,
    file: string,
): void {
    if (!/^[0-9]+$/.test(pullRequest))
        throw new FileError(
            "environment",
            "PULL_REQUEST",
            "must be the number of a pull request",
        );
    if (!isNotEmpty(file)) return;
    stream("gh", [
        "pr",
        "comment",
        pullRequest,
        "--repo",
        repository,
        "--edit-last",
        "--create-if-none",
        "--body-file",
        file,
    ]);
}

/** The branch the last run of the readiness report wrote to, for the one pull request a lasting report updates. */
export function currentBranch(): string {
    return capture("git", ["rev-parse", "--abbrev-ref", "HEAD"]).trim();
}
