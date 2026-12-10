// The budgets of the moments and of the hosted jobs (R39, R40): thresholds of the model, held by the
// limits the workflows declare.

/** The job that runs each moment, and the threshold that bounds it. The commit moment is the job of the folders in the one CI of the monorepo; it calls the reusable check, whose limit it gives. */
export const JOBS: readonly (readonly [string, string, string])[] = [
    ["ci.yml", "folders", "maxCommitMomentSeconds"],
    ["ci.yml", "whole-tree", "maxCommitMomentSeconds"],
    ["plan.yml", "plan", "maxReviewMomentSeconds"],
    ["apply.yml", "plan", "maxPromotionPlanSeconds"],
    ["apply.yml", "apply", "maxPromotionApplySeconds"],
    ["drift.yml", "drift", "maxRuntimeMomentSeconds"],
];

export interface Job {
    readonly "timeout-minutes"?: number;
    readonly with?: { readonly "timeout-minutes"?: number };
}

/** The limit of a job in minutes: its own, or the one it gives the reusable workflow it calls. */
export function limit(job: Job): number | undefined {
    return job["timeout-minutes"] ?? job.with?.["timeout-minutes"];
}

const key = (workflow: string, job: string): string =>
    `${workflow}\u0000${job}`;
export { key as jobKey };

/** `found` is {(workflow, job): the job}; `budgets` {(workflow, job): seconds}. */
export function timeFaults(
    found: ReadonlyMap<string, Job>,
    budgets: ReadonlyMap<string, number>,
): string[] {
    const faults: string[] = [];
    for (const [id, seconds] of budgets) {
        const name = id.replace("\u0000", ", ");
        const job = found.get(id);
        const minutes = job === undefined ? undefined : limit(job);
        if (job === undefined) faults.push(`(${name}): no such job`);
        else if (minutes === undefined) faults.push(`(${name}): no time limit`);
        else if (minutes * 60 > seconds)
            faults.push(
                `(${name}): its limit exceeds the budget of ${String(seconds)} s`,
            );
    }
    return faults;
}

export interface Workflow {
    readonly on?: unknown;
    readonly true?: unknown;
    readonly jobs: Readonly<Record<string, unknown>>;
}

/** What a change of this folder starts: the workflows of the pipeline, and the one job of the CI that checks this folder. */
export const PIPELINE_WORKFLOWS = [
    "plan.yml",
    "apply.yml",
    "drift.yml",
    "updates.yml",
];
export const CHECK_JOB: readonly [string, string] = ["ci.yml", "folders"];

export function startedByThisFolder(
    found: Readonly<Record<string, Workflow>>,
): Record<string, Workflow> {
    const kept: Record<string, Workflow> = {};
    for (const name of PIPELINE_WORKFLOWS) {
        const workflow = found[name];
        if (workflow !== undefined) kept[name] = workflow;
    }
    const [name, id] = CHECK_JOB;
    const ci = found[name];
    if (ci !== undefined && id in ci.jobs)
        kept[name] = { ...ci, jobs: { [id]: ci.jobs[id] } };
    return kept;
}

/** {event: the number of jobs it starts}, over {workflow name: workflow}. */
export function jobsPerEvent(
    found: Readonly<Record<string, Workflow>>,
): Record<string, number> {
    const count: Record<string, number> = {};
    for (const workflow of Object.values(found)) {
        // YAML 1.1 reads the key `on` as the boolean true.
        const events = workflow.on ?? workflow.true;
        const names =
            typeof events === "string"
                ? [events]
                : Array.isArray(events)
                  ? (events as string[])
                  : Object.keys((events ?? {}) as object);
        for (const event of names)
            count[event] =
                (count[event] ?? 0) + Object.keys(workflow.jobs).length;
    }
    return count;
}
