// Whether a run may publish the preview of a pull request, and of which one (ADR 0002). The run that
// publishes holds the token of the preview bucket, so it must be the default branch's file, started at
// the end of a build of a pull request; the number is read from the event and nothing else. The
// workflow carries no condition of its own: this is the one place the decision is taken.

/** What GitHub tells the run: GITHUB_EVENT_NAME, GITHUB_REF, GITHUB_REPOSITORY and the payload of the event. */
export interface RunContext {
    eventName: string;
    ref: string;
    repository: string;
    event: unknown;
}

export type PreviewRun = { publish: number } | { skip: string };

interface Payload {
    repository?: { default_branch?: unknown };
    workflow_run?: {
        conclusion?: unknown;
        event?: unknown;
        head_repository?: { full_name?: unknown } | null;
        pull_requests?: { number?: unknown }[];
    };
}

const MAX_NUMBER = 999_999_999;

const payloadOf = (run: RunContext): Payload => (typeof run.event === "object" && run.event !== null ? run.event : {}) as Payload;

// A build of a fork, or one that did not succeed, has no preview: the run says so and publishes nothing.
function skipOf(run: RunContext): string | null {
    const build = payloadOf(run).workflow_run;
    if (build?.head_repository?.full_name !== run.repository) return "the pull request comes from another repository";
    if (build.conclusion !== "success") return `the build ended in ${String(build.conclusion)}`;
    return null;
}

function numberOf(run: RunContext): number | null {
    const number = payloadOf(run).workflow_run?.pull_requests?.[0]?.number;
    return typeof number === "number" && Number.isInteger(number) && number >= 1 && number <= MAX_NUMBER ? number : null;
}

/** Why this run must not publish any preview; empty when it is the default branch's, at the end of a build of a pull request with a plain number. */
export function previewRefusals(run: RunContext): string[] {
    const payload = payloadOf(run);
    const out: string[] = [];
    if (run.eventName !== "workflow_run") out.push(`the run was started by ${run.eventName}, not by the end of a build (workflow_run)`);
    const branch = payload.repository?.default_branch;
    const main = typeof branch === "string" && branch !== "" ? `refs/heads/${branch}` : undefined;
    if (!main || run.ref !== main) out.push(`the run is on ${run.ref}, not on the default branch ${main ?? "(not named by the event)"}`);
    const build = payload.workflow_run;
    if (build?.event !== "pull_request") out.push(`the build was started by ${String(build?.event)}, not by a pull request`);
    if (skipOf(run) === null && numberOf(run) === null) out.push("the number of the pull request is not a plain integer");
    return out;
}

/** The pull request whose preview this run publishes, or why it publishes none; throws when the run must not publish at all. */
export function previewRun(run: RunContext): PreviewRun {
    const refusals = previewRefusals(run);
    if (refusals.length) throw new Error(`no preview is published: ${refusals.join("; ")}`);
    const skip = skipOf(run);
    if (skip) return { skip };
    const number = numberOf(run);
    if (number === null) throw new Error("no preview is published: the number of the pull request is not a plain integer");
    return { publish: number };
}
