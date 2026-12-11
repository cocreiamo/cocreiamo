// The four DORA measures read from the runs of the pipeline (requirement
// theFourDoraMeasuresAreReadFromThePipelineRuns). The measures of the same names in metrics.ts read the
// work records and the git history; these read what GitHub holds of the deployments themselves: the
// completed runs on main of the workflows listed in facts.deployWorkflows. The time a pull request waits
// for review and the queue is the flow measure (flow.ts), not repeated here.
import type { RunsACommand } from "../../../core/src/process.ts";
import { lastCompleteWeek, moment } from "./metrics.ts";

export const DEFINITION_VERSION = "1";
const MINUTE = 60_000;
const DAY = 86_400_000;

/** A completed run on main of a deploy workflow, as the boundary parses it. */
export interface DeployRun {
    readonly workflow: string;
    readonly outcome: "success" | "failure";
    /** When the commit the run deploys was made on main. */
    readonly committed: number;
    readonly started: number;
    readonly finished: number;
}

/** The measures of one ISO week; null where the week has nothing to measure. */
export interface Week {
    readonly week: string;
    readonly deployments: number;
    readonly change_lead_time_minutes: number | null;
    readonly change_failure_rate: number | null;
    readonly time_to_restore_minutes: number | null;
    readonly failures_not_restored: number;
}

/** The jq filter `gh api` applies to each page of runs: one JSON object per line. */
export const RUN_FILTER =
    ".workflow_runs[] | {conclusion, run_started_at, updated_at, committed: .head_commit.timestamp}";

/** The API path of the completed runs on main of `workflow` created on or after `since` (yyyy-mm-dd). */
export function runsPath(
    repository: string,
    workflow: string,
    since: string,
): string {
    const created = encodeURIComponent(`>=${since}`);
    return `repos/${repository}/actions/workflows/${workflow}.yml/runs?branch=main&status=completed&per_page=100&created=${created}`;
}

function instant(value: unknown, field: string, where: string): number {
    const at = typeof value === "string" ? moment(value) : null;
    if (at === null)
        throw new Error(
            `${where}: \`${field}\` is not a time: ${String(value)}`,
        );
    return at;
}

/** The deployments among the lines `gh api` printed for `workflow`: a run that succeeded or failed; a cancelled, skipped or timed-out-by-hand run is neither. A line that is not a run is a fault naming the workflow, never skipped. */
export function parseRuns(workflow: string, output: string): DeployRun[] {
    const runs: DeployRun[] = [];
    for (const [index, line] of output.split("\n").entries()) {
        if (line.trim() === "") continue;
        const where = `${workflow}, line ${String(index + 1)}`;
        let value: unknown;
        try {
            value = JSON.parse(line);
        } catch (fault) {
            throw new Error(`${where}: not JSON`, { cause: fault });
        }
        if (typeof value !== "object" || value === null)
            throw new Error(`${where}: not a run`);
        const run = value as Record<string, unknown>;
        const conclusion = run["conclusion"];
        if (conclusion !== "success" && conclusion !== "failure") continue;
        runs.push({
            workflow,
            outcome: conclusion,
            committed: instant(run["committed"], "committed", where),
            started: instant(run["run_started_at"], "run_started_at", where),
            finished: instant(run["updated_at"], "updated_at", where),
        });
    }
    return runs;
}

/** The deployments of every workflow since `since`, read through the port; a failed read is a fault, never an empty history. */
export function readRuns(
    runner: RunsACommand,
    repository: string,
    workflows: readonly string[],
    since: string,
): DeployRun[] {
    return workflows.flatMap((workflow) => {
        const result = runner.run("gh", [
            "api",
            "--paginate",
            runsPath(repository, workflow, since),
            "--jq",
            RUN_FILTER,
        ]);
        if (result.status !== 0)
            throw new Error(
                `gh api, runs of ${workflow}: ${result.stderr.trim() || "no answer"}`,
            );
        return parseRuns(workflow, result.stdout);
    });
}

/** The ISO week label (`2026-W50`) of an instant, in UTC. */
export function weekOf(at: number): string {
    const day = new Date(at).toISOString().slice(0, 10);
    const next = new Date(Date.parse(`${day}T00:00:00Z`) + 7 * DAY);
    return lastCompleteWeek(next.toISOString().slice(0, 10)).week;
}

/** The week labels from the week of `since` to the week of `until`, both yyyy-mm-dd, oldest first. */
export function weeksBetween(since: string, until: string): string[] {
    const first = Date.parse(`${since}T00:00:00Z`);
    const last = Date.parse(`${until}T00:00:00Z`);
    const weeks: string[] = [];
    for (let at = first; at <= last; at += 7 * DAY) weeks.push(weekOf(at));
    const end = weekOf(last);
    if (weeks.at(-1) !== end) weeks.push(end);
    return weeks;
}

function median(values: readonly number[]): number | null {
    if (values.length === 0) return null;
    const ordered = values.toSorted((a, b) => a - b);
    const middle = Math.floor(ordered.length / 2);
    const high = ordered[middle] ?? 0;
    return Math.round(
        ordered.length % 2 === 1
            ? high
            : ((ordered[middle - 1] ?? high) + high) / 2,
    );
}

/** For each failed deployment, the minutes to the end of the next successful run of the same workflow, or null while none followed. */
export function restores(
    runs: readonly DeployRun[],
): (readonly [DeployRun, number | null])[] {
    const ordered = runs.toSorted((a, b) => a.started - b.started);
    return ordered
        .filter((run) => run.outcome === "failure")
        .map((failure) => {
            const next = ordered.find(
                (other) =>
                    other.workflow === failure.workflow &&
                    other.outcome === "success" &&
                    other.started > failure.started,
            );
            return [
                failure,
                next === undefined
                    ? null
                    : Math.round((next.finished - failure.started) / MINUTE),
            ] as const;
        });
}

function inPeriod(at: number, since: string, until: string): boolean {
    const day = new Date(at).toISOString().slice(0, 10);
    return day >= since && day <= until;
}

/** The four measures of every ISO week from `since` to `until` (yyyy-mm-dd, UTC). A run belongs to the week it started in; a restore to the week of its failure. */
export function weekly(
    runs: readonly DeployRun[],
    since: string,
    until: string,
): Week[] {
    const inside = runs.filter((r) => inPeriod(r.started, since, until));
    const repaired = restores(runs).filter(([failure]) =>
        inPeriod(failure.started, since, until),
    );
    return weeksBetween(since, until).map((week) => {
        const of = inside.filter((r) => weekOf(r.started) === week);
        const succeeded = of.filter((r) => r.outcome === "success");
        const failed = of.length - succeeded.length;
        const restored = repaired.filter(
            ([failure]) => weekOf(failure.started) === week,
        );
        return {
            week,
            deployments: succeeded.length,
            change_lead_time_minutes: median(
                succeeded.map((r) =>
                    Math.max(
                        0,
                        Math.round((r.finished - r.committed) / MINUTE),
                    ),
                ),
            ),
            change_failure_rate:
                of.length === 0
                    ? null
                    : Math.round((failed / of.length) * 1000) / 1000,
            time_to_restore_minutes: median(
                restored.flatMap(([, minutes]) =>
                    minutes === null ? [] : [minutes],
                ),
            ),
            failures_not_restored: restored.filter(
                ([, minutes]) => minutes === null,
            ).length,
        };
    });
}

function cell(value: number | null): string {
    return value === null ? "" : String(value);
}

/** The report: one row per week, then what each measure reads. */
export function render(
    weeks: readonly Week[],
    workflows: readonly string[],
    since: string,
    until: string,
): string {
    const lines = [
        "# The four DORA measures, from the runs of the pipeline",
        "",
        `Definition version ${DEFINITION_VERSION}. Period ${since} to ${until} (UTC, ISO weeks); the last week may be partial. An empty cell is nothing to measure, never zero.`,
        "",
        "| Week | Deployments | Lead time (min, median) | Change failure rate | Time to restore (min, median) | Failures not yet restored |",
        "| --- | --- | --- | --- | --- | --- |",
        ...weeks.map(
            (w) =>
                `| ${w.week} | ${String(w.deployments)} | ${cell(w.change_lead_time_minutes)} | ${cell(w.change_failure_rate)} | ${cell(w.time_to_restore_minutes)} | ${String(w.failures_not_restored)} |`,
        ),
        "",
        "## What each measure reads",
        "",
        `- Deployment: a successful completed run on \`main\` of ${workflows.map((w) => `\`${w}\``).join(", ")}. A cancelled or skipped run is neither a deployment nor a failure.`,
        "- Lead time: from the commit on `main` that the run deploys to the end of its successful run. The time before the merge is the lead time of the flow measures.",
        "- Change failure rate: failed over completed deployments of the week.",
        "- Time to restore: from the start of a failed deployment to the end of the next successful run of the same workflow; the week is the one of the failure.",
        "- No threshold is stated: the founder sets it.",
        "",
    ];
    return lines.join("\n");
}
