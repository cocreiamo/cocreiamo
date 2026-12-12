// The flow of the work through the pull requests of a monorepo, measured once a day from what GitHub
// holds (requirements flowIsMeasuredDailyFromTheReadOfEachMonorepo and
// aFlowTargetMissedTwoDaysRunningOpensOneWorkItem). The read is made by the command with `gh` and
// handed here as JSON; everything below is a pure function of it, of the day and of the series so far.
// The facts (window, bound, targets, the queue of each repository) are shared/facts/flow.cue.
import { FileError } from "../../../core/src/errors.ts";
import {
    DATED_COST_OF_DELAY,
    recordText,
    titleSlug,
} from "../../../core/src/work.ts";

export const DEFINITION_VERSION = "1";
export const FLOW_HEADER =
    "day,repository,measure,value,target,met,definition_version";
export const AUTHOR = "platform / flow-report (script)";
export const WAITING_FOUNDER = "waiting-founder";
const HOUR = 3_600_000;
const DAY = 86_400_000;

/** The GraphQL query of the pull requests: the bounds multiply to at most 54 000 nodes of check data (30 pull requests, 3 commits, 10 suites of the Actions app, 20 runs, 3 annotations); at 150 000 GitHub answered "Resource limits for this query exceeded". */
export const PULL_REQUESTS_QUERY = `query($owner: String!, $name: String!) {
  repository(owner: $owner, name: $name) {
    open: pullRequests(states: OPEN, first: 50, orderBy: {field: CREATED_AT, direction: DESC}) {
      nodes { number createdAt isDraft author { __typename } }
    }
    merged: pullRequests(states: MERGED, first: 30, orderBy: {field: UPDATED_AT, direction: DESC}) {
      nodes {
        number createdAt mergedAt author { __typename }
        timelineItems(itemTypes: [REMOVED_FROM_MERGE_QUEUE_EVENT], first: 10) {
          nodes { ... on RemovedFromMergeQueueEvent { createdAt reason } }
        }
        commits(last: 3) {
          nodes { commit { oid committedDate checkSuites(first: 10, filterBy: {appId: 15368}) {
            nodes { checkRuns(first: 20) { nodes { name conclusion annotations(first: 3) { nodes { message } } } } }
          } } }
        }
      }
    }
  }
}`;

/** The GraphQL query of the check runs of the failed queue runs, by the node ids of their check suites. */
export const SUITES_QUERY = `query($ids: [ID!]!) {
  nodes(ids: $ids) {
    ... on CheckSuite { id checkRuns(first: 20) { nodes { name conclusion annotations(first: 3) { nodes { message } } } } }
  }
}`;

export type Cause = "rate-limit" | "github-5xx" | "flaky" | "real";
export const CAUSES: readonly Cause[] = [
    "rate-limit",
    "github-5xx",
    "flaky",
    "real",
];
export type Ejection = "conflict" | "failed-checks" | "manual" | "other";
export const EJECTIONS: readonly Ejection[] = [
    "conflict",
    "failed-checks",
    "manual",
    "other",
];

export interface CheckRun {
    readonly name: string;
    readonly conclusion: string | null;
    readonly messages: readonly string[];
}

export interface Commit {
    readonly oid: string;
    readonly committed: number;
    readonly runs: readonly CheckRun[];
}

export interface OpenPull {
    readonly number: number;
    readonly created: number;
    readonly bot: boolean;
}

export interface MergedPull {
    readonly number: number;
    readonly created: number;
    readonly merged: number;
    readonly bot: boolean;
    readonly ejections: readonly {
        readonly at: number;
        readonly reason: string;
    }[];
    readonly commits: readonly Commit[];
}

export interface QueueRun {
    readonly branch: string;
    readonly created: number;
    readonly updated: number;
    readonly conclusion: string | null;
    readonly suite: string;
}

/** What the command read of one repository, parsed. */
export interface Read {
    readonly open: readonly OpenPull[];
    readonly merged: readonly MergedPull[];
    readonly queue: readonly QueueRun[];
    /** The check runs of each failed queue run, by the node id of its check suite. */
    readonly suites: ReadonlyMap<string, readonly CheckRun[]>;
}

export interface Queue {
    readonly kind: "github" | "trunk";
    readonly event: string;
    readonly prefix: string;
}

export interface RepositoryFacts {
    readonly owner: string;
    readonly required: readonly string[];
    readonly queue: Queue;
}

export interface Targets {
    readonly lead_time_median_hours: number;
    readonly wip_agent_pull_requests: number;
    readonly first_pass_yield: number;
    readonly queue_run_minutes: number;
    readonly infrastructure_failure_rate: number;
}

/** A record of work/ labelled waiting-founder: its stem and the instant the label was last written. */
export interface Waiting {
    readonly stem: string;
    readonly since: number;
}

// ---- Parsing the answer of GitHub at the boundary ------------------------------------------

type Json = Record<string, unknown>;

function object(value: unknown, where: string): Json {
    if (value === null || typeof value !== "object" || Array.isArray(value))
        throw new FileError("github", where, "is not an object");
    return value as Json;
}

function list(value: unknown, where: string): unknown[] {
    if (!Array.isArray(value))
        throw new FileError("github", where, "is not a list");
    return value;
}

function nodes(value: unknown, where: string): unknown[] {
    return list(object(value, where)["nodes"], `${where}.nodes`);
}

function instant(value: unknown, where: string): number {
    const at = typeof value === "string" ? Date.parse(value) : Number.NaN;
    if (Number.isNaN(at)) throw new FileError("github", where, "is not a time");
    return at;
}

function string(value: unknown, where: string): string {
    if (typeof value !== "string")
        throw new FileError("github", where, "is not a text");
    return value;
}

function nullableString(value: unknown, where: string): string | null {
    return value === null || value === undefined ? null : string(value, where);
}

function isBot(author: unknown): boolean {
    return (
        author !== null &&
        typeof author === "object" &&
        (author as Json)["__typename"] === "Bot"
    );
}

function checkRuns(value: unknown, where: string): CheckRun[] {
    return nodes(value, where).map((raw, i) => {
        const run = object(raw, `${where}[${String(i)}]`);
        const annotations = run["annotations"];
        return {
            name: string(run["name"], `${where}[${String(i)}].name`),
            conclusion: nullableString(
                run["conclusion"],
                `${where}[${String(i)}].conclusion`,
            ),
            messages:
                annotations === null || annotations === undefined
                    ? []
                    : nodes(
                          annotations,
                          `${where}[${String(i)}].annotations`,
                      ).map((a) =>
                          String(object(a, "annotation")["message"] ?? ""),
                      ),
        };
    });
}

/** The pull requests of the answer to PULL_REQUESTS_QUERY. */
export function parsePulls(answer: unknown): Pick<Read, "open" | "merged"> {
    const data = object(object(answer, "answer")["data"], "data");
    const repository = object(data["repository"], "data.repository");
    const open = nodes(repository["open"], "open").map((raw, i): OpenPull => {
        const pull = object(raw, `open[${String(i)}]`);
        return {
            number: Number(pull["number"]),
            created: instant(pull["createdAt"], `open[${String(i)}].createdAt`),
            bot: isBot(pull["author"]),
        };
    });
    const merged = nodes(repository["merged"], "merged").map(
        (raw, i): MergedPull => {
            const where = `merged[${String(i)}]`;
            const pull = object(raw, where);
            return {
                number: Number(pull["number"]),
                created: instant(pull["createdAt"], `${where}.createdAt`),
                merged: instant(pull["mergedAt"], `${where}.mergedAt`),
                bot: isBot(pull["author"]),
                ejections: nodes(
                    pull["timelineItems"],
                    `${where}.timelineItems`,
                ).map((e, j) => {
                    const event = object(
                        e,
                        `${where}.timelineItems[${String(j)}]`,
                    );
                    return {
                        at: instant(
                            event["createdAt"],
                            `${where}.timelineItems[${String(j)}].createdAt`,
                        ),
                        reason: String(event["reason"] ?? ""),
                    };
                }),
                commits: nodes(pull["commits"], `${where}.commits`).map(
                    (c, j) => {
                        const at = `${where}.commits[${String(j)}]`;
                        const commit = object(
                            object(c, at)["commit"],
                            `${at}.commit`,
                        );
                        return {
                            oid: string(commit["oid"], `${at}.oid`),
                            committed: instant(
                                commit["committedDate"],
                                `${at}.committedDate`,
                            ),
                            runs: nodes(
                                commit["checkSuites"],
                                `${at}.checkSuites`,
                            ).flatMap((s, k) =>
                                checkRuns(
                                    object(
                                        s,
                                        `${at}.checkSuites[${String(k)}]`,
                                    )["checkRuns"],
                                    `${at}.checkRuns`,
                                ),
                            ),
                        };
                    },
                ),
            };
        },
    );
    return { open, merged };
}

/** The queue runs of the answer of `GET /repos/{owner}/{repo}/actions/runs`: only those on a branch of the queue. */
export function parseQueueRuns(answer: unknown, queue: Queue): QueueRun[] {
    return list(
        object(answer, "answer")["workflow_runs"],
        "workflow_runs",
    ).flatMap((raw, i) => {
        const where = `workflow_runs[${String(i)}]`;
        const run = object(raw, where);
        const branch = string(run["head_branch"] ?? "", `${where}.head_branch`);
        if (run["event"] !== queue.event || !branch.startsWith(queue.prefix))
            return [];
        return [
            {
                branch,
                created: instant(run["created_at"], `${where}.created_at`),
                updated: instant(run["updated_at"], `${where}.updated_at`),
                conclusion: nullableString(
                    run["conclusion"],
                    `${where}.conclusion`,
                ),
                suite: string(
                    run["check_suite_node_id"],
                    `${where}.check_suite_node_id`,
                ),
            },
        ];
    });
}

/** The check runs of the answer to SUITES_QUERY, by suite. */
export function parseSuites(answer: unknown): Map<string, CheckRun[]> {
    const found = new Map<string, CheckRun[]>();
    const data = object(object(answer, "answer")["data"], "data");
    for (const [i, raw] of list(data["nodes"], "data.nodes").entries()) {
        if (raw === null) continue;
        const suite = object(raw, `data.nodes[${String(i)}]`);
        found.set(
            string(suite["id"], `data.nodes[${String(i)}].id`),
            checkRuns(suite["checkRuns"], "checkRuns"),
        );
    }
    return found;
}

/** The node ids of the check suites of the failed queue runs, at most `bound`. */
export function failedSuites(
    runs: readonly QueueRun[],
    bound: number,
): string[] {
    return runs
        .filter((r) => isFailure(r.conclusion))
        .map((r) => r.suite)
        .slice(0, bound);
}

// ---- The measures ------------------------------------------------------------------------

const FAILED = new Set([
    "FAILURE",
    "TIMED_OUT",
    "STARTUP_FAILURE",
    "failure",
    "timed_out",
    "startup_failure",
]);
const PASSED = new Set(["SUCCESS", "success"]);
const isFailure = (conclusion: string | null): boolean =>
    conclusion !== null && FAILED.has(conclusion);

const RATE_LIMIT = /rate limit|secondary rate|\b429\b|too many requests/i;
const SERVER_ERROR =
    /\b50[0-4]\b|internal server error|bad gateway|service unavailable|gateway time-?out/i;

/** The cause of a failed run from its messages; `retried` is whether the same check passed later on the same code. */
export function causeOf(messages: readonly string[], retried: boolean): Cause {
    const text = messages.join("\n");
    if (RATE_LIMIT.test(text)) return "rate-limit";
    if (SERVER_ERROR.test(text)) return "github-5xx";
    return retried ? "flaky" : "real";
}

/** The class of the reason GitHub gives when it removes a pull request from the queue. */
export function ejectionOf(reason: string): Ejection {
    if (/conflict/i.test(reason)) return "conflict";
    if (/check|fail|timed? ?out/i.test(reason)) return "failed-checks";
    if (/manual|dequeued by|removed by/i.test(reason)) return "manual";
    return "other";
}

/** The value at fraction `p` of the ordered values, by the nearest rank; null for no value. */
export function percentile(
    values: readonly number[],
    p: number,
): number | null {
    if (values.length === 0) return null;
    const ordered = values.toSorted((a, b) => a - b);
    const rank = Math.max(1, Math.ceil(p * ordered.length));
    return ordered[rank - 1] ?? null;
}

const round = (value: number | null, digits = 2): number | null =>
    value === null ? null : Math.round(value * 10 ** digits) / 10 ** digits;

const PULL = /pr-(\d+)/;

/** The queue entries: the runs of one branch of the queue are one entry, from the first created to the last updated. */
export function queueEntries(runs: readonly QueueRun[]): {
    branch: string;
    pull: number | null;
    start: number;
    end: number;
    failed: QueueRun[];
    passed: boolean;
}[] {
    const byBranch = new Map<string, QueueRun[]>();
    for (const run of runs)
        byBranch.set(run.branch, [...(byBranch.get(run.branch) ?? []), run]);
    return [...byBranch].map(([branch, of]) => {
        const failed = of.filter((r) => isFailure(r.conclusion));
        const number = PULL.exec(branch)?.[1];
        return {
            branch,
            pull: number === undefined ? null : Number(number),
            start: Math.min(...of.map((r) => r.created)),
            end: Math.max(...of.map((r) => r.updated)),
            failed,
            passed:
                failed.length === 0 &&
                of.every(
                    (r) => r.conclusion !== null && PASSED.has(r.conclusion),
                ),
        };
    });
}

export type Measures = Readonly<Record<string, number | null>>;

/** The measures of one repository over the window ending at `now`. */
export function measure(
    read: Read,
    facts: RepositoryFacts,
    waiting: readonly Waiting[] | null,
    now: number,
    windowDays: number,
): Measures {
    const since = now - windowDays * DAY;
    const required = new Set(facts.required);
    const merged = read.merged.filter(
        (p) => p.merged >= since && p.merged <= now,
    );
    const leads = merged.map((p) => (p.merged - p.created) / HOUR);

    const failures: Cause[] = [];
    let requiredRuns = 0;
    let firstPass = 0;
    for (const pull of merged) {
        let clean = true;
        for (const commit of pull.commits) {
            for (const run of commit.runs.filter((r) => required.has(r.name))) {
                requiredRuns += 1;
                if (!isFailure(run.conclusion)) continue;
                clean = false;
                const retried = commit.runs.some(
                    (other) =>
                        other.name === run.name &&
                        other.conclusion !== null &&
                        PASSED.has(other.conclusion),
                );
                failures.push(causeOf(run.messages, retried));
            }
        }
        if (pull.ejections.length > 0) clean = false;
        if (clean) firstPass += 1;
    }

    const entries = queueEntries(
        read.queue.filter((r) => r.created >= since && r.created <= now),
    );
    for (const entry of entries) {
        requiredRuns += 1;
        if (entry.failed.length === 0) continue;
        const pull = read.merged.find((p) => p.number === entry.pull);
        const later = entries.some(
            (e) => e.pull === entry.pull && e.passed && e.start > entry.end,
        );
        const pushedSince =
            pull?.commits.some((c) => c.committed > entry.start) ?? true;
        const messages = entry.failed.flatMap((r) =>
            (read.suites.get(r.suite) ?? []).flatMap((c) => c.messages),
        );
        failures.push(causeOf(messages, later && !pushedSince));
    }

    const ejections = read.merged
        .flatMap((p) => p.ejections)
        .filter((e) => e.at >= since && e.at <= now);
    const agents = read.open.filter((p) => !p.bot);
    const ages = agents.map((p) => (now - p.created) / HOUR);
    const passedEntries = entries
        .filter((e) => e.passed)
        .map((e) => (e.end - e.start) / 60_000);
    const infrastructure = failures.filter(
        (c) => c === "rate-limit" || c === "github-5xx",
    ).length;
    const waits = (waiting ?? []).map((w) => (now - w.since) / HOUR);

    const found: Record<string, number | null> = {
        lead_time_median_hours: round(percentile(leads, 0.5)),
        lead_time_p85_hours: round(percentile(leads, 0.85)),
        merged_pull_requests: merged.length,
        wip_agent_pull_requests: agents.length,
        wip_older_than_one_day: ages.filter((a) => a > 24).length,
        wip_older_than_three_days: ages.filter((a) => a > 72).length,
        first_pass_yield:
            merged.length === 0 ? null : round(firstPass / merged.length, 3),
        queue_ejections:
            facts.queue.kind === "github" ? ejections.length : null,
    };
    for (const kind of EJECTIONS)
        found[`queue_ejections_${kind.replace("-", "_")}`] =
            facts.queue.kind === "github"
                ? ejections.filter((e) => ejectionOf(e.reason) === kind).length
                : null;
    for (const cause of CAUSES)
        found[`ci_failures_${cause.replace("-", "_")}`] = failures.filter(
            (c) => c === cause,
        ).length;
    found["infrastructure_failure_rate"] =
        requiredRuns === 0 ? null : round(infrastructure / requiredRuns, 3);
    found["queue_run_minutes"] = round(percentile(passedEntries, 0.5));
    found["waiting_founder_records"] = waiting === null ? null : waiting.length;
    found["waiting_founder_max_hours"] = round(
        waits.length === 0 ? null : Math.max(...waits),
    );
    return found;
}

// ---- The targets, the series and the alarm --------------------------------------------------

/** Whether a value meets its target: a missing value is neither met nor missed. */
export function met(
    measureName: string,
    value: number | null,
    targets: Targets,
): boolean | null {
    if (value === null) return null;
    switch (measureName) {
        case "lead_time_median_hours":
            return value < targets.lead_time_median_hours;
        case "wip_agent_pull_requests":
            return value <= targets.wip_agent_pull_requests;
        case "first_pass_yield":
            return value >= targets.first_pass_yield;
        case "queue_run_minutes":
            return value <= targets.queue_run_minutes;
        case "infrastructure_failure_rate":
            return value < targets.infrastructure_failure_rate;
        default:
            return null;
    }
}

function targetOf(measureName: string, targets: Targets): number | null {
    const value = (targets as unknown as Record<string, number | undefined>)[
        measureName
    ];
    return value ?? null;
}

/** The lines of the day for one repository that the series does not hold yet (the header first when it is empty). */
export function flowLines(
    existing: string,
    day: string,
    repository: string,
    measures: Measures,
    targets: Targets,
): string[] {
    const held = new Set(
        existing
            .split("\n")
            .filter((l) => l !== "")
            .map((l) => l.split(",").slice(0, 3).join("\0")),
    );
    const lines = existing.trim() === "" ? [FLOW_HEADER] : [];
    for (const [name, value] of Object.entries(measures)) {
        if (held.has(`${day}\0${repository}\0${name}`)) continue;
        const target = targetOf(name, targets);
        const verdict = met(name, value, targets);
        lines.push(
            [
                day,
                repository,
                name,
                value === null ? "" : String(value),
                target === null ? "" : String(target),
                verdict === null ? "" : verdict ? "yes" : "no",
                DEFINITION_VERSION,
            ].join(","),
        );
    }
    return lines;
}

export interface FlowRow {
    readonly day: string;
    readonly repository: string;
    readonly measure: string;
    readonly value: string;
    readonly target: string;
    readonly met: string;
}

export function parseFlow(text: string): FlowRow[] {
    return text
        .split("\n")
        .filter((l) => l !== "" && l !== FLOW_HEADER)
        .map((line) => {
            const [
                day = "",
                repository = "",
                measureName = "",
                value = "",
                target = "",
                verdict = "",
            ] = line.split(",");
            return {
                day,
                repository,
                measure: measureName,
                value,
                target,
                met: verdict,
            };
        });
}

const dayBefore = (day: string, n: number): string =>
    new Date(Date.parse(`${day}T00:00:00Z`) - n * DAY)
        .toISOString()
        .slice(0, 10);

/** [repository, measure] whose target was missed on each of the `days` days ending `today`. */
export function missedRunning(
    rows: readonly FlowRow[],
    today: string,
    days: number,
): [string, string][] {
    const missed = new Set(
        rows
            .filter((r) => r.met === "no")
            .map((r) => `${r.day}\0${r.repository}\0${r.measure}`),
    );
    const found: [string, string][] = [];
    for (const row of rows) {
        if (row.day !== today || row.met !== "no") continue;
        const running = Array.from({ length: days }, (_, i) =>
            dayBefore(today, i),
        ).every((d) => missed.has(`${d}\0${row.repository}\0${row.measure}`));
        if (running) found.push([row.repository, row.measure]);
    }
    return found;
}

export const alarmSource = (repository: string, measureName: string): string =>
    `flow:${repository}:${measureName}`;

/** The work records to write for the targets missed running: [stem, text], none for a source an open record holds. */
export function alarms(
    missed: readonly [string, string][],
    rows: readonly FlowRow[],
    today: string,
    days: number,
    openSources: ReadonlySet<string>,
): [string, string][] {
    return missed
        .filter(
            ([repository, name]) =>
                !openSources.has(alarmSource(repository, name)),
        )
        .map(([repository, name]) => {
            const recent = rows
                .filter(
                    (r) => r.repository === repository && r.measure === name,
                )
                .filter((r) => r.day > dayBefore(today, days) && r.day <= today)
                .map((r) => `- ${r.day}: ${r.value} (target ${r.target})`)
                .join("\n");
            const title = `Flow: ${repository} misses ${name} ${String(days)} days running`;
            return [
                `${today}-${titleSlug(title)}`,
                recordText({
                    kind: "work-item",
                    owner: "platform",
                    author: AUTHOR,
                    created: today,
                    title,
                    description: `The daily flow measure (architecture/metrics/flow.csv) missed the target of ${name} for ${repository} on ${String(days)} days running:\n\n${recent}\n\nFind the cause and remove it, or bring the founder a change of the target (shared/facts/flow.cue).`,
                    source: alarmSource(repository, name),
                    priority: "high",
                    costOfDelay: DATED_COST_OF_DELAY,
                    reason: "an alarm of the daily flow measure; no change is waiting on it yet",
                    note: "opened by flow:report",
                }),
            ];
        });
}

const show = (value: number | null | undefined, unit = ""): string =>
    value === null || value === undefined ? "n/a" : `${String(value)}${unit}`;

const mark = (
    name: string,
    value: number | null | undefined,
    targets: Targets,
): string => {
    const verdict = met(name, value ?? null, targets);
    return verdict === null ? "" : verdict ? "" : " (missed)";
};

const percent = (v: number | null | undefined): string =>
    v === null || v === undefined
        ? "n/a"
        : `${String(Math.round(v * 1000) / 10)}%`;

/** The flow line of the day for one repository. */
export function flowLine(
    day: string,
    repository: string,
    m: Measures,
    targets: Targets,
): string {
    return [
        `flow ${day} ${repository}:`,
        `lead time median ${show(m["lead_time_median_hours"], "h")}${mark("lead_time_median_hours", m["lead_time_median_hours"], targets)}, p85 ${show(m["lead_time_p85_hours"], "h")};`,
        `WIP ${show(m["wip_agent_pull_requests"])}${mark("wip_agent_pull_requests", m["wip_agent_pull_requests"], targets)} (>1d ${show(m["wip_older_than_one_day"])}, >3d ${show(m["wip_older_than_three_days"])});`,
        `first-pass yield ${percent(m["first_pass_yield"])}${mark("first_pass_yield", m["first_pass_yield"], targets)};`,
        `ejections ${show(m["queue_ejections"])} (conflict ${show(m["queue_ejections_conflict"])}, checks ${show(m["queue_ejections_failed_checks"])});`,
        `CI failures rate-limit ${show(m["ci_failures_rate_limit"])}, 5xx ${show(m["ci_failures_github_5xx"])}, flaky ${show(m["ci_failures_flaky"])}, real ${show(m["ci_failures_real"])}, infrastructure ${percent(m["infrastructure_failure_rate"])}${mark("infrastructure_failure_rate", m["infrastructure_failure_rate"], targets)};`,
        `queue run ${show(m["queue_run_minutes"], "min")}${mark("queue_run_minutes", m["queue_run_minutes"], targets)};`,
        `waiting on the founder ${show(m["waiting_founder_records"])} (longest ${show(m["waiting_founder_max_hours"], "h")})`,
    ].join(" ");
}
