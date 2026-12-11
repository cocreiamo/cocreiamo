// How a pull request flows to main: the two rules no native setting of GitHub enforces, as pure
// functions of what `gh pr list` answers. A pull request targets main (no stack), and the agents keep
// at most a fixed number of pull requests open in one repository (a limit of work in progress). The
// limits are facts of shared/facts/flow.cue; the I/O is bin/flow-check.ts.
import { FileError } from "../../../core/src/errors.ts";

/** An open pull request, as `gh pr list --json number,createdAt,body,baseRefName` answers it. */
export interface OpenPullRequest {
    readonly number: number;
    readonly createdAt: string;
    readonly body: string;
    readonly baseRefName: string;
}

export interface FlowFacts {
    readonly defaultBranch: string;
    readonly agentWipLimit: number;
    readonly agentMarker: string;
}

/** The fault of a pull request whose base is not the default branch, or null. */
export function stackFault(
    number: number,
    base: string,
    flow: Pick<FlowFacts, "defaultBranch">,
): string | null {
    return base === flow.defaultBranch
        ? null
        : `#${number} targets ${base}, not ${flow.defaultBranch}: a stack of pull requests lands twice and conflicts with every merge; change its base to ${flow.defaultBranch}, merge ${flow.defaultBranch} into it, and keep unfinished work behind a flag or an abstraction`;
}

/** Whether an agent opened the pull request: its body carries the line every agent writes. */
export const byAgent = (
    pr: Pick<OpenPullRequest, "body">,
    flow: Pick<FlowFacts, "agentMarker">,
): boolean => pr.body.includes(flow.agentMarker);

/**
 * When the check landed on the default branch, or null while it has not landed: the oldest of the
 * committer dates of the commits of that branch that touched it, one a line, as `git log --format=%cI`
 * prints them, written in UTC like the `createdAt` of GitHub so the two compare as text.
 */
export function landedAt(lines: string): string | null {
    const dates = lines
        .split("\n")
        .map((line) => line.trim())
        .filter((line) => line !== "")
        .map((line) => new Date(line).toISOString().replace(/\.\d{3}Z$/, "Z"))
        .toSorted();
    return dates[0] ?? null;
}

/**
 * The fault of a pull request of an agent opened beyond the limit of work in progress, or null. The
 * limit binds only a pull request opened after the check landed (`landed`): the work already open
 * when it arrived is never held back, so the check cannot block its own cleanup. Such a pull request
 * fails when `agentWipLimit` or more pull requests of the agents opened before it are still open; it
 * never counts itself, and one opened after it never counts against it.
 */
export function wipFault(
    number: number,
    open: readonly OpenPullRequest[],
    flow: Pick<FlowFacts, "agentWipLimit" | "agentMarker">,
    landed: string | null,
): string | null {
    const self = open.find((pr) => pr.number === number);
    if (landed === null || self === undefined || !byAgent(self, flow))
        return null;
    if (self.createdAt < landed) return null;
    const ahead = open
        .filter(
            (pr) =>
                pr.number !== number &&
                byAgent(pr, flow) &&
                pr.createdAt < self.createdAt,
        )
        .toSorted(
            (a, b) =>
                a.createdAt.localeCompare(b.createdAt) || a.number - b.number,
        );
    if (ahead.length < flow.agentWipLimit) return null;
    const names = ahead.map((pr) => `#${pr.number}`).join(", ");
    return `#${number} was opened while ${ahead.length} pull requests of the agents were open, at or beyond the limit of ${flow.agentWipLimit} (shared/facts/flow.cue): land or close one of ${names} first; this check passes again when it is within the limit`;
}

const SOURCE = "gh pr list";

/** The answer of `gh pr list --json number,createdAt,body,baseRefName`, checked at the boundary. */
export function parseOpenPullRequests(answer: unknown): OpenPullRequest[] {
    if (!Array.isArray(answer))
        throw new FileError(SOURCE, "(root)", "is not a list");
    return answer.map((raw: unknown, index) => {
        const item = raw as Record<string, unknown> | null;
        const where = `[${index}]`;
        if (item === null || typeof item !== "object")
            throw new FileError(SOURCE, where, "is not an object");
        const { number, createdAt, body, baseRefName } = item;
        if (typeof number !== "number")
            throw new FileError(SOURCE, `${where}.number`, "is not a number");
        for (const [name, value] of [
            ["createdAt", createdAt],
            ["body", body],
            ["baseRefName", baseRefName],
        ] as const)
            if (typeof value !== "string")
                throw new FileError(
                    SOURCE,
                    `${where}.${name}`,
                    "is not a string",
                );
        return {
            number,
            createdAt: createdAt as string,
            body: body as string,
            baseRefName: baseRefName as string,
        };
    });
}
