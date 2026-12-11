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
 * The fault of a pull request of an agent beyond the limit of work in progress, or null. The open
 * pull requests of the agents are ranked by when they were opened; the first `agentWipLimit` pass,
 * so the limit holds back the newest and never the work already under way.
 */
export function wipFault(
    number: number,
    open: readonly OpenPullRequest[],
    flow: Pick<FlowFacts, "agentWipLimit" | "agentMarker">,
): string | null {
    const agents = open
        .filter((pr) => byAgent(pr, flow))
        .toSorted(
            (a, b) =>
                a.createdAt.localeCompare(b.createdAt) || a.number - b.number,
        );
    const rank = agents.findIndex((pr) => pr.number === number);
    if (rank < flow.agentWipLimit) return null;
    const ahead = agents
        .slice(0, flow.agentWipLimit)
        .map((pr) => `#${pr.number}`)
        .join(", ");
    return `#${number} is open pull request ${rank + 1} of the agents, beyond the limit of ${flow.agentWipLimit} (shared/facts/flow.cue): land or close one of ${ahead} first; this check passes again when it is within the limit`;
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
