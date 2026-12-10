// The pull request a scheduled workflow keeps open and updates (the weekly readiness report, the due scan):
// the records it already holds are brought into the working tree, so the run does not write them again,
// and what the pull request says is written from the records the run added.
import { stream } from "../../../shared/core/src/index.ts";

import { outputLine } from "./output.ts";
import {
    openBranch,
    openHeads,
    periodName,
    type Period,
} from "./pull-request-branch.ts";

export interface Adoption {
    /** The prefix of the head branch of the open pull request, such as `readiness/`. */
    readonly prefix: string;
    /** The branch the pull requests go to. */
    readonly base: string;
    /** When no pull request is open: name the branch by this period under the prefix; none leaves it empty. */
    readonly fallback: Period | "none";
    /** The paths whose whole content is taken from the open branch. */
    readonly take: readonly string[];
}

/** Brings the open pull request's records in and returns the output that names its branch. */
export function adoptOpenPullRequest(
    adoption: Adoption,
    repository: string | undefined,
    today: Date,
): string {
    const branch = openBranch(
        openHeads(adoption.base, repository),
        adoption.prefix,
    );
    const named =
        branch === "" && adoption.fallback !== "none"
            ? `${adoption.prefix}${periodName(adoption.fallback, today)}`
            : branch;
    if (branch !== "") {
        stream("git", [
            "fetch",
            "--no-tags",
            "origin",
            `refs/heads/${branch}:refs/remotes/origin/${branch}`,
        ]);
        if (adoption.take.length > 0)
            stream("git", [
                "checkout",
                `origin/${branch}`,
                "--",
                ...adoption.take,
            ]);
    }
    return outputLine("branch", named);
}
