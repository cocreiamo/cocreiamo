// The critical path of the commit moment, read from the runs of the default branch (requirement
// criticalPathOfTheCommitMomentWithinBudget).
//
// The path of a run is the time from its start to the end of its last job, as the platform reports the
// jobs. The median of the last completed, successful runs is compared with the budget; the check fails
// when it is above. The budget is the threshold of the requirement (the test compares the two), and the
// default is that threshold, never a larger one. The platform is read through `gh --json`, and the
// decisions are functions of what they are given.
import { capture, FileError, parseJsonText } from "../../../core/src/index.ts";

export const BUDGET_SECONDS = 300;

export interface Job {
    readonly completedAt?: string | null;
}

export interface WorkflowRun {
    readonly startedAt: string;
    readonly jobs: readonly Job[];
}

function secondsBetween(start: string, end: string): number {
    return (Date.parse(end) - Date.parse(start)) / 1000;
}

/** From the start of the run to the end of the last of its jobs that completed; undefined when none did. */
export function criticalPathSeconds(run: WorkflowRun): number | undefined {
    const ends = run.jobs.flatMap((job) =>
        job.completedAt ? [job.completedAt] : [],
    );
    if (ends.length === 0) return undefined;
    return secondsBetween(
        run.startedAt,
        ends.reduce((a, b) => (Date.parse(b) > Date.parse(a) ? b : a)),
    );
}

export function median(values: readonly number[]): number {
    const ordered = values.toSorted((a, b) => a - b);
    const middle = Math.floor(ordered.length / 2);
    const high = ordered[middle] ?? 0;
    return ordered.length % 2 === 1
        ? high
        : ((ordered[middle - 1] ?? 0) + high) / 2;
}

/** The runs' median path above the budget, and no run to measure. */
export function pathFaults(
    runs: readonly WorkflowRun[],
    budget: number,
): string[] {
    const paths = runs.flatMap((run) => {
        const path = criticalPathSeconds(run);
        return path === undefined ? [] : [path];
    });
    if (paths.length === 0) return ["no completed run to measure"];
    const middle = median(paths);
    if (middle > budget)
        return [
            `the median critical path of ${String(paths.length)} runs is ${middle.toFixed(0)} s, above the budget of ${String(budget)} s` +
                "; read the jobs of the slowest run and move work off the longest chain of `needs`",
        ];
    return [];
}

function ghJson(args: readonly string[]): unknown {
    return parseJsonText(`gh ${args.join(" ")}`, capture("gh", args));
}

function items(source: string, value: unknown): Record<string, unknown>[] {
    if (!Array.isArray(value)) throw new FileError(source, "", "is not a list");
    return value.map((item) => {
        if (item === null || typeof item !== "object")
            throw new FileError(
                source,
                "",
                "holds an item that is not a table",
            );
        return item as Record<string, unknown>;
    });
}

function jobsOf(runNumber: number): Job[] {
    const view = ghJson(["run", "view", String(runNumber), "--json", "jobs"]);
    const jobs = (view as Record<string, unknown> | null)?.["jobs"];
    return items(`gh run view ${String(runNumber)}`, jobs).map((job) => {
        const completedAt = job["completedAt"];
        return typeof completedAt === "string" ? { completedAt } : {};
    });
}

/** The last `count` successful completed runs of `workflow` on `branch`, with their jobs. */
export function readRuns(
    workflow: string,
    branch: string,
    count: number,
): WorkflowRun[] {
    const listed = items(
        "gh run list",
        ghJson([
            "run",
            "list",
            "--workflow",
            workflow,
            "--branch",
            branch,
            "--status",
            "completed",
            "--limit",
            String(count * 3),
            "--json",
            "databaseId,conclusion,startedAt",
        ]),
    );
    const runs: WorkflowRun[] = [];
    for (const item of listed) {
        if (item["conclusion"] !== "success") continue;
        const id = item["databaseId"];
        const startedAt = item["startedAt"];
        if (typeof id !== "number" || typeof startedAt !== "string") continue;
        runs.push({ startedAt, jobs: jobsOf(id) });
        if (runs.length === count) break;
    }
    return runs;
}
