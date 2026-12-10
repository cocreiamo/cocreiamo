// The four DORA measures, computed from the data GitHub holds: the runs on the default branch of the workflows
// that deploy, and the merged pull requests (requirement theFourDoraMeasuresAreReadFromThePipelineRuns). A
// cancelled or skipped run is neither a deployment nor a failure; a week with nothing to measure has an
// empty value and never zero; no threshold is stated.

/** The workflows whose run on `main` is a deployment; a workflow added to deploy something is added here. */
export const DEPLOY_WORKFLOWS = [
    "apply.yml",
    "deploy-build-cache.yml",
    "deploy-sites.yml",
    "deploy-status.yml",
] as const;
export const DEFINITION_VERSION = "1";
export const DEFAULT_SINCE = "2026-11-27";

export interface Run {
    readonly workflow: string;
    readonly conclusion: string | null;
    readonly started: string | null;
    readonly finished: string | null;
}
export interface Pull {
    readonly merged: string | null;
    readonly first_commit: string | null;
}
export interface Week {
    deployment_frequency: number;
    change_lead_time_minutes: number | null;
    change_failure_rate: number | null;
    time_to_restore_minutes: number | null;
    open_failures: number;
}

const DAY = 86_400_000;
const at = (text: string | null | undefined): Date | null => {
    if (text === null || text === undefined) return null;
    const when = new Date(text);
    return Number.isNaN(when.getTime()) ? null : when;
};
const minutes = (start: Date, end: Date): number =>
    Math.round((end.getTime() - start.getTime()) / 60_000);
const median = (values: readonly number[]): number | null => {
    if (values.length === 0) return null;
    const sorted = values.toSorted((a, b) => a - b);
    const middle = sorted.length >> 1;
    const value =
        sorted.length % 2 === 1
            ? (sorted[middle] ?? 0)
            : ((sorted[middle - 1] ?? 0) + (sorted[middle] ?? 0)) / 2;
    return Math.round(value);
};

/** The ISO week label of a moment, in UTC. */
export function weekOf(when: Date): string {
    const thursday = new Date(
        Date.UTC(when.getUTCFullYear(), when.getUTCMonth(), when.getUTCDate()),
    );
    thursday.setUTCDate(
        thursday.getUTCDate() + 4 - (thursday.getUTCDay() || 7),
    );
    const start = Date.UTC(thursday.getUTCFullYear(), 0, 1);
    const number = Math.ceil(((thursday.getTime() - start) / DAY + 1) / 7);
    return `${String(thursday.getUTCFullYear())}-W${String(number).padStart(2, "0")}`;
}

/** The week labels from the week of `since` to the week of `until`, oldest first; both are days yyyy-mm-dd. */
export function weeksBetween(since: string, until: string): string[] {
    const end = Date.parse(until);
    const first = new Date(`${since}T00:00:00Z`);
    let day = first.getTime() - ((first.getUTCDay() || 7) - 1) * DAY;
    const found: string[] = [];
    while (day <= end) {
        found.push(weekOf(new Date(day)));
        day += 7 * DAY;
    }
    return found;
}

const inPeriod = (when: Date, since: string, until: string): boolean => {
    const day = when.toISOString().slice(0, 10);
    return since <= day && day <= until;
};

interface Deployment {
    readonly workflow: string;
    readonly conclusion: "success" | "failure";
    readonly started: Date;
    readonly finished: Date;
}

/** The completed runs that succeeded or failed, oldest start first. */
export function deployments(runs: readonly Run[]): Deployment[] {
    const found: Deployment[] = [];
    for (const run of runs) {
        const started = at(run.started);
        if (
            started === null ||
            (run.conclusion !== "success" && run.conclusion !== "failure")
        )
            continue;
        found.push({
            workflow: run.workflow,
            conclusion: run.conclusion,
            started,
            finished: at(run.finished) ?? started,
        });
    }
    return found.toSorted((a, b) => a.started.getTime() - b.started.getTime());
}

/** For each failed deployment, its start and the minutes to the next success of the same workflow, or null. */
export function restores(
    deploys: readonly Deployment[],
): [Date, number | null][] {
    const found: [Date, number | null][] = [];
    deploys.forEach((run, index) => {
        if (run.conclusion !== "failure") return;
        const later = deploys
            .slice(index + 1)
            .find(
                (other) =>
                    other.workflow === run.workflow &&
                    other.conclusion === "success",
            );
        found.push([
            run.started,
            later === undefined ? null : minutes(run.started, later.finished),
        ]);
    });
    return found;
}

/** The merge moment and the minutes from the first commit to it, of the pull requests that name both. */
export function leadTimes(pulls: readonly Pull[]): [Date, number][] {
    const found: [Date, number][] = [];
    for (const pull of pulls) {
        const merged = at(pull.merged);
        const first = at(pull.first_commit);
        if (merged !== null && first !== null && merged >= first)
            found.push([merged, minutes(first, merged)]);
    }
    return found;
}

/** The measures of every week of the period; a value with nothing to measure is null. */
export function weekly(
    runs: readonly Run[],
    pulls: readonly Pull[],
    since: string,
    until: string,
): Record<string, Week> {
    const rows = new Map<
        string,
        {
            ok: number;
            failed: number;
            lead: number[];
            restore: number[];
            open: number;
        }
    >();
    for (const week of weeksBetween(since, until))
        rows.set(week, { ok: 0, failed: 0, lead: [], restore: [], open: 0 });
    const all = deployments(runs);
    for (const run of all) {
        if (!inPeriod(run.started, since, until)) continue;
        const row = rows.get(weekOf(run.started));
        if (row === undefined) continue;
        if (run.conclusion === "success") row.ok += 1;
        else row.failed += 1;
    }
    for (const [merged, lead] of leadTimes(pulls))
        if (inPeriod(merged, since, until))
            rows.get(weekOf(merged))?.lead.push(lead);
    for (const [started, restore] of restores(all)) {
        if (!inPeriod(started, since, until)) continue;
        const row = rows.get(weekOf(started));
        if (row === undefined) continue;
        if (restore === null) row.open += 1;
        else row.restore.push(restore);
    }
    const table: Record<string, Week> = {};
    for (const [week, row] of rows) {
        const completed = row.ok + row.failed;
        table[week] = {
            deployment_frequency: row.ok,
            change_lead_time_minutes: median(row.lead),
            change_failure_rate:
                completed > 0
                    ? Math.round((row.failed / completed) * 1000) / 1000
                    : null,
            time_to_restore_minutes: median(row.restore),
            open_failures: row.open,
        };
    }
    return table;
}

const cell = (value: number | null): string =>
    value === null ? "" : String(value);

export function render(
    table: Record<string, Week>,
    since: string,
    until: string,
    opened: number | null,
    recovery: number | null,
): string {
    const lines = [
        "# The four DORA measures",
        "",
        `Generated by \`mise run metrics:report-dora -- --write\`; do not edit by hand. Definition version ${DEFINITION_VERSION}. Period ${since} to ${until} (UTC, ISO weeks); the last week may be partial. An empty cell is no data, never zero.`,
        "",
        "| Week | Deployments | Lead time (min, median) | Change failure rate | Time to restore (min, median) | Failures not yet restored |",
        "| --- | --- | --- | --- | --- | --- |",
    ];
    for (const [week, row] of Object.entries(table))
        lines.push(
            `| ${week} | ${String(row.deployment_frequency)} | ${cell(row.change_lead_time_minutes)} | ${cell(row.change_failure_rate)} | ${cell(row.time_to_restore_minutes)} | ${String(row.open_failures)} |`,
        );
    lines.push(
        "",
        `Incident records (problem reports) opened in the period: ${cell(opened)}; median minutes to done: ${cell(recovery)}.`,
        "",
        "## What each measure reads",
        "",
        `- Deployment: a successful completed run on \`main\` of ${DEPLOY_WORKFLOWS.map((w) => `\`${w}\``).join(", ")}. A run that found nothing to apply still counts; a cancelled or skipped run does not.`,
        "- Lead time: from the first commit of a merged pull request to its merge into `main`; the deploy after the merge is not added.",
        "- Change failure rate: failed over completed deployments of the week of the run.",
        "- Time to restore: from a failed deployment to the next successful run of the same workflow; the week is the one of the failure.",
        "- No threshold is stated: the founder sets it.",
        "",
    );
    return lines.join("\n");
}

export { median };
