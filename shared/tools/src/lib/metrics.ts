// The measures of the way of working, generated from the work records and the git history
// (requirement `metricsAreGeneratedFromRecordsAndHistory` and the seven that follow it).
//
// Each measure follows the measurement information model of ISO/IEC/IEEE 15939 (annex A): an
// information need, answered by an indicator with its decision criterion, which is a derived measure
// given by a function of base measures, each with its method and scale. The model of each measure is
// written in its requirement; here is what each reads, and only from timestamps and fields already in
// git and in the records. The delivery measures carry the names of DORA.
//
//   deployment frequency       first-parent commits of HEAD dated in the period, and their number per week
//   change lead time           minutes from the commit that added a work record to the commit at which
//                              its state last became `done`; only for a done record
//   change failure rate        done work items that a problem report links, over the done work items
//   failed deployment recovery minutes from the commit that added a problem report to the commit at
//   time                       which its state last became `done`
//   rework rate                done work items reopened (a change of state from `done` to another) or
//                              re-judged (a verdict after the first), over the done work items
//   rejected verdicts          Log entries `- <time> verdict rejected by <agent> / <instance> (<model>)`,
//                              and their share of all verdicts
//   cost per work item         the tokens and the seconds in the fenced block ```lot-close of the body,
//                              summed over the agents; no block, or one that is not well formed, is no
//                              cost, never zero
//
// A work item is in the period by the day it was opened. The series (`--series FILE`, by convention
// `metrics/series.csv`) is an append-only time series in git: one line per week per measure,
// `week,measure,value,threshold,definition_version`, written for the last complete ISO week before today
// and never for a week and a measure that are already there. The threshold is empty until the founder
// sets one; the definition version is DEFINITION_VERSION, raised when a definition of a measure changes.
// `--check-series FILE` fails when the history of the file in git ever deleted or changed a line.
// `--security FILE.json` adds the security measures of the week, read from a file that the caller makes
// from the platform's alerts and the lock files; a missing value is never written as zero.
import { appendFileSync, existsSync, mkdirSync, readFileSync } from "node:fs";
import { dirname, join } from "node:path";

import { capture } from "../../../core/src/index.ts";
import { closeCommentFaults, BLOCK } from "../../../core/src/lots.ts";
import {
    dayOf,
    isoDay,
    parse,
    readRecords,
    type Fields,
    type FieldValue,
} from "../../../core/src/work.ts";

const VERDICT =
    /^- \S+ verdict (accepted|rejected) by [a-z0-9]+(-[a-z0-9]+)* \/ \S+ \([a-z0-9.-]+\)\s*$/;
export const DEFINITION_VERSION = "1";
export const SERIES_HEADER = "week,measure,value,threshold,definition_version";

/** The measures of the series: its name, and where the summary holds the value. */
export const SERIES_MEASURES: readonly (readonly [string, string])[] = [
    ["deployment_frequency", "deployments"],
    ["change_lead_time_minutes", "median_change_lead_minutes"],
    ["change_failure_rate", "change_failure_rate"],
    [
        "failed_deployment_recovery_time_minutes",
        "median_failed_deployment_recovery_minutes",
    ],
    ["rework_rate", "rework_rate"],
    ["rejected_verdict_rate", "rejected_verdict_rate"],
    ["tokens", "tokens"],
    ["seconds", "seconds"],
];

/** The security measures: the name in the series, and the key the input file holds it under. They are read from a file, never computed here: the alerts and the registries are the platform's. */
export const SECURITY_MEASURES: readonly (readonly [string, string])[] = [
    ["open_vulnerabilities_critical", "critical"],
    ["open_vulnerabilities_high", "high"],
    ["open_vulnerabilities_medium", "medium"],
    ["open_vulnerabilities_low", "low"],
    ["median_days_to_patch", "median_days_to_patch"],
    ["libyear", "libyear"],
];
const DAY = /^\d{4}-\d{2}-\d{2}$/;
/** The summary keys that are fractions: written with a decimal point, as the series always held them. */
const FRACTIONS = new Set([
    "change_failure_rate",
    "rework_rate",
    "rejected_verdict_rate",
    "deployments_per_week",
]);

// The keys of the JSON the report prints stay as the tool always wrote them.
/* eslint-disable @typescript-eslint/naming-convention */

export interface Cost {
    tokens: number;
    seconds: number;
}

/** One work item: what is measured of it. */
export interface Row {
    record: string;
    state: string | null;
    lead_minutes: number | null;
    rework: number;
    verdicts: number;
    rejected_verdicts: number;
    escaped_defects: number;
    cost: Cost | null;
}

/** One problem report. */
export interface ProblemReport {
    record: string;
    recovery_minutes: number | null;
    cost: Cost | null;
}

export interface Summary {
    work_items: number;
    done: number;
    deployments: number;
    deployments_per_week: number | null;
    median_change_lead_minutes: number | null;
    escaped_defects: number;
    change_failure_rate: number | null;
    median_failed_deployment_recovery_minutes: number | null;
    rework_rate: number | null;
    verdicts: number;
    rejected_verdicts: number;
    rejected_verdict_rate: number | null;
    items_with_cost: number;
    tokens: number;
    seconds: number;
}

/** The commits that touched a record: the ISO time and the state (null where the file is absent). */
export type History = readonly (readonly [
    time: string,
    state: string | null,
])[];

/** The values of a week by the key of each measure; a value that is absent is null. */
export type Totals = Readonly<Record<string, number | null>>;

/** Round half to even, as the figures of the series were always rounded. */
function roundEven(value: number): number {
    const floor = Math.floor(value);
    const difference = value - floor;
    if (difference < 0.5) return floor;
    if (difference > 0.5) return floor + 1;
    return floor % 2 === 0 ? floor : floor + 1;
}

const TIME =
    /^\d{4}-\d{2}-\d{2}(?:[T ]\d{2}:\d{2}(?::\d{2}(?:\.\d+)?)?(Z|[+-]\d{2}:?\d{2})?)?$/;

/** The instant of an ISO 8601 text in milliseconds, or null; a time with no zone is UTC. */
export function moment(text: string): number | null {
    if (!TIME.test(text)) return null;
    const normal = text.replace(" ", "T");
    const zoned =
        normal.includes("T") && !/(Z|[+-]\d{2}:?\d{2})$/.test(normal)
            ? `${normal}Z`
            : normal;
    const found = Date.parse(zoned);
    return Number.isNaN(found) ? null : found;
}

function stateIn(text: string | null): string | null {
    if (text === null) return null;
    const state = parse(text)?.fields["state"];
    return typeof state === "string" ? state : null;
}

/** Minutes from the first commit of the record to the commit at which its state last became `done`; null unless the record is done at the end of its history. */
export function leadMinutes(history: History): number | null {
    const last = history.at(-1);
    if (last === undefined || last[1] !== "done") return null;
    let entered = history.length - 1;
    while (entered > 0 && history[entered - 1]?.[1] === "done") entered -= 1;
    const opened = moment(history[0]?.[0] ?? "");
    const done = moment(history[entered]?.[0] ?? "");
    if (opened === null || done === null || done < opened) return null;
    return roundEven((done - opened) / 60_000);
}

/** The changes of state from `done` to another state. */
export function reopenings(history: History): number {
    let count = 0;
    for (let i = 1; i < history.length; i++)
        if (history[i - 1]?.[1] === "done" && history[i]?.[1] !== "done")
            count += 1;
    return count;
}

/** The verdicts of the Log, in order. */
export function verdicts(body: string): ("accepted" | "rejected")[] {
    const log = `\n${body}`.split("\n## Log").slice(1).join("\n## Log");
    const found: ("accepted" | "rejected")[] = [];
    for (const line of log.split("\n")) {
        const match = VERDICT.exec(line);
        if (match?.[1] === "accepted" || match?.[1] === "rejected")
            found.push(match[1]);
    }
    return found;
}

/** Reopenings plus re-judgements: the verdicts after the first. */
export function rework(history: History, body: string): number {
    return reopenings(history) + Math.max(0, verdicts(body).length - 1);
}

export function rejected(body: string): number {
    return verdicts(body).filter((v) => v === "rejected").length;
}

function linksName(link: FieldValue, stem: string): boolean {
    if (typeof link !== "string") return false;
    const last = (link.split("#")[0] ?? "").split("/").at(-1);
    return last === stem || last === `${stem}.md`;
}

/** {stem: problem reports that link it} for each record that is done. */
export function escapedDefects(
    records: readonly (readonly [string, Fields])[],
): Record<string, number> {
    const done = new Set(
        records.filter(([, f]) => f["state"] === "done").map(([s]) => s),
    );
    const found: Record<string, number> = {};
    for (const stem of done) found[stem] = 0;
    for (const [, fields] of records) {
        if (fields["type"] !== "problem-report") continue;
        const links = Array.isArray(fields["links"]) ? fields["links"] : [];
        for (const item of done)
            if (links.some((link) => linksName(link, item)))
                found[item] = (found[item] ?? 0) + 1;
    }
    return found;
}

/** {tokens, seconds} summed over the agents of the lot-close block of the body, or null when it has none or is not well formed. */
export function cost(body: string): Cost | null {
    if (closeCommentFaults(body).length > 0) return null;
    const block = BLOCK.exec(body)?.[1];
    if (block === undefined) return null;
    const totals: Cost = { tokens: 0, seconds: 0 };
    for (const line of block.split("\n")) {
        const at = line.indexOf(": ");
        if (at < 0) continue;
        const kind = (line.slice(0, at).split("_")[0] ?? "") as string;
        const value = Number(line.slice(at + 2));
        if (kind === "tokens") totals.tokens += value;
        else if (kind === "seconds") totals.seconds += value;
    }
    return totals;
}

export function inPeriod(
    opened: string,
    since: string | null,
    until: string | null,
): boolean {
    return (
        (since === null || opened >= since) &&
        (until === null || opened <= until)
    );
}

function measures(
    stem: string,
    fields: Fields,
    body: string,
    history: History,
    escaped: number,
): Row {
    const state = fields["state"];
    return {
        record: stem,
        state: typeof state === "string" ? state : null,
        lead_minutes: leadMinutes(history),
        rework: rework(history, body),
        verdicts: verdicts(body).length,
        rejected_verdicts: rejected(body),
        escaped_defects: escaped,
        cost: cost(body),
    };
}

function rate(part: number, whole: number): number | null {
    return whole === 0 ? null : Math.round((part / whole) * 1000) / 1000;
}

function median(values: readonly number[]): number | null {
    if (values.length === 0) return null;
    const ordered = values.toSorted((a, b) => a - b);
    const middle = Math.floor(ordered.length / 2);
    const high = ordered[middle] ?? 0;
    return roundEven(
        ordered.length % 2 === 1
            ? high
            : ((ordered[middle - 1] ?? 0) + high) / 2,
    );
}

function present(values: readonly (number | null)[]): number[] {
    return values.flatMap((v) => (v === null ? [] : [v]));
}

/** The derived measures over the rows of the work items, the rows of the problem reports and `times`, the ISO times of the deployments in the period. */
export function summary(
    rows: readonly Row[],
    reports: readonly ProblemReport[],
    times: readonly string[],
    since: string | null = null,
    until: string | null = null,
): Summary {
    const done = rows.filter((r) => r.state === "done");
    const costs = rows.flatMap((r) => (r.cost === null ? [] : [r.cost]));
    const verdictCount = rows.reduce((n, r) => n + r.verdicts, 0);
    const rejectedCount = rows.reduce((n, r) => n + r.rejected_verdicts, 0);
    return {
        work_items: rows.length,
        done: done.length,
        deployments: times.length,
        deployments_per_week: perWeek(times, since, until),
        median_change_lead_minutes: median(
            present(rows.map((r) => r.lead_minutes)),
        ),
        escaped_defects: rows.reduce((n, r) => n + r.escaped_defects, 0),
        change_failure_rate: rate(
            done.filter((r) => r.escaped_defects > 0).length,
            done.length,
        ),
        median_failed_deployment_recovery_minutes: median(
            present(reports.map((r) => r.recovery_minutes)),
        ),
        rework_rate: rate(done.filter((r) => r.rework > 0).length, done.length),
        verdicts: verdictCount,
        rejected_verdicts: rejectedCount,
        rejected_verdict_rate: rate(rejectedCount, verdictCount),
        items_with_cost: costs.length,
        tokens: costs.reduce((n, c) => n + c.tokens, 0),
        seconds: costs.reduce((n, c) => n + c.seconds, 0),
    };
}

const MILLISECONDS_PER_DAY = 86_400_000;

function daysBetween(first: string, last: string): number {
    const a = dayOf(first);
    const b = dayOf(last);
    if (a === null || b === null) throw new Error(`not days: ${first} ${last}`);
    return Math.round((b.getTime() - a.getTime()) / MILLISECONDS_PER_DAY);
}

/** Deployments per week over the period: the span between `since` and `until`, or between the first and the last deployment, and never less than one week. */
export function perWeek(
    times: readonly string[],
    since: string | null = null,
    until: string | null = null,
): number | null {
    const moments = times
        .flatMap((text) => {
            const at = moment(text);
            return at === null ? [] : [{ at, day: text.slice(0, 10) }];
        })
        .toSorted((a, b) => a.at - b.at);
    const first = moments[0];
    const last = moments.at(-1);
    if (first === undefined || last === undefined) return null;
    const weeks = Math.max(
        1,
        (daysBetween(since ?? first.day, until ?? last.day) + 1) / 7,
    );
    return Math.round((moments.length / weeks) * 100) / 100;
}

function cell(value: string | number | null | undefined): string {
    return value === null || value === undefined ? "n/a" : String(value);
}

function figure(key: string, value: number | null): string {
    if (value !== null && FRACTIONS.has(key) && Number.isInteger(value))
        return `${String(value)}.0`;
    return cell(value);
}

/** The report as a table of the work items and the lines of the summary. */
export function render(rows: readonly Row[], totals: Summary): string {
    const lines = [
        "record | state | lead min | rework | rejected | escaped | tokens | seconds",
    ];
    for (const r of rows)
        lines.push(
            [
                r.record,
                r.state,
                r.lead_minutes,
                r.rework,
                r.rejected_verdicts,
                r.escaped_defects,
                r.cost?.tokens,
                r.cost?.seconds,
            ]
                .map(cell)
                .join(" | "),
        );
    lines.push("", "summary");
    for (const [key, value] of Object.entries(totals))
        lines.push(`${key}: ${figure(key, value)}`);
    return `${lines.join("\n")}\n`;
}

// ---- The history -------------------------------------------------------------------

/** The output of git, or null when it fails. */
function git(root: string, ...args: string[]): string | null {
    try {
        return capture("git", ["-C", root, ...args]);
    } catch {
        return null;
    }
}

/** The commits that touched work/<stem>.md, oldest first; the state is null where the file is absent. Empty without git or without a commit. */
export function historyOf(root: string, stem: string): History {
    const path = `work/${stem}.md`;
    const listing = git(
        root,
        "log",
        "--reverse",
        "--format=%H %aI",
        "--",
        path,
    );
    return (listing ?? "")
        .split("\n")
        .filter((line) => line !== "")
        .map((line): [string, string | null] => {
            const space = line.indexOf(" ");
            const sha = line.slice(0, space);
            return [
                line.slice(space + 1),
                stateIn(git(root, "show", `${sha}:${path}`)),
            ];
        });
}

// ---- The report --------------------------------------------------------------------

/** The ISO times of the first-parent commits of HEAD in the period. */
export function deploymentTimes(
    root: string,
    since: string | null,
    until: string | null,
): string[] {
    const listing = git(root, "log", "--first-parent", "--format=%aI") ?? "";
    return listing
        .split("\n")
        .filter(
            (line) => line !== "" && inPeriod(line.slice(0, 10), since, until),
        );
}

export interface Report {
    records: Row[];
    problem_reports: ProblemReport[];
    summary: Summary;
}

/** The work item rows, the problem report rows and the summary of the records of `root`. */
export function report(
    root: string,
    since: string | null = null,
    until: string | null = null,
): Report {
    const records: (readonly [string, Fields, string])[] = [];
    for (const [stem, text] of readRecords(root)) {
        const parsed = parse(text);
        if (parsed !== null) records.push([stem, parsed.fields, parsed.body]);
    }
    const escaped = escapedDefects(records.map(([s, f]) => [s, f]));
    const rows: Row[] = [];
    const reports: ProblemReport[] = [];
    for (const [stem, fields, body] of records) {
        const created = fields["created"];
        const opened = typeof created === "string" ? created : "";
        const kind = fields["type"];
        if (
            (kind !== "work-item" && kind !== "problem-report") ||
            !DAY.test(opened) ||
            !inPeriod(opened, since, until)
        )
            continue;
        const history = historyOf(root, stem);
        if (kind === "problem-report")
            reports.push({
                record: stem,
                recovery_minutes: leadMinutes(history),
                cost: cost(body),
            });
        else
            rows.push(
                measures(stem, fields, body, history, escaped[stem] ?? 0),
            );
    }
    const times = deploymentTimes(root, since, until);
    return {
        records: rows,
        problem_reports: reports,
        summary: summary(rows, reports, times, since, until),
    };
}

// ---- The series --------------------------------------------------------------------

function addDays(day: string, days: number): string {
    const start = dayOf(day);
    if (start === null) throw new Error(`not a day: ${day}`);
    return isoDay(new Date(start.getTime() + days * MILLISECONDS_PER_DAY));
}

/** The label, the Monday and the Sunday of the ISO week before the one of `today`. */
export function lastCompleteWeek(today: string): {
    week: string;
    monday: string;
    sunday: string;
} {
    const start = dayOf(today);
    if (start === null) throw new Error(`not a day: ${today}`);
    const weekday = (start.getUTCDay() + 6) % 7;
    const monday = addDays(today, -(weekday + 7));
    const first = dayOf(monday);
    if (first === null) throw new Error(`not a day: ${monday}`);
    const thursday = new Date(first.getTime() + 3 * MILLISECONDS_PER_DAY);
    const year = thursday.getUTCFullYear();
    const newYear = Date.UTC(year, 0, 1);
    const number =
        Math.floor((thursday.getTime() - newYear) / MILLISECONDS_PER_DAY / 7) +
        1;
    return {
        week: `${String(year)}-W${String(number).padStart(2, "0")}`,
        monday,
        sunday: addDays(monday, 6),
    };
}

/** The security measures of a week from the text of the input file, by the key of each; a value that is absent is null, and one that is not a non-negative number is a fault. */
export function securityTotals(text: string): Record<string, number | null> {
    const document: unknown = JSON.parse(text);
    if (
        document === null ||
        typeof document !== "object" ||
        Array.isArray(document)
    )
        throw new TypeError("the security file is not an object");
    const held = document as Record<string, unknown>;
    const found: Record<string, number | null> = {};
    for (const [, key] of SECURITY_MEASURES) {
        const value = held[key];
        if (value === undefined || value === null) found[key] = null;
        else if (typeof value !== "number" || value < 0)
            throw new RangeError(`${key} is not a non-negative number`);
        else found[key] = value;
    }
    return found;
}

/** The lines to append for `week` given the text of the file so far: the header when the file is empty, then each measure of the week that the file does not hold. */
export function seriesLines(
    existing: string,
    week: string,
    totals: Totals,
    measuresOfWeek: readonly (readonly [string, string])[] = SERIES_MEASURES,
): string[] {
    const held = new Set(
        existing
            .split("\n")
            .filter((line) => line !== "")
            .map((line) => line.split(",").slice(0, 2).join("\0")),
    );
    const lines = existing.trim() === "" ? [SERIES_HEADER] : [];
    for (const [name, key] of measuresOfWeek) {
        if (held.has(`${week}\0${name}`)) continue;
        const value = totals[key] ?? null;
        lines.push(
            `${week},${name},${value === null ? "" : figure(key, value)},,${DEFINITION_VERSION}`,
        );
    }
    return lines;
}

/** Appends the last complete week to the file and returns the lines written. `security` is the text of the security file, whose measures are written beside the others. */
export function appendSeries(
    root: string,
    path: string,
    today: string,
    security: string | null = null,
): string[] {
    const { week, monday, sunday } = lastCompleteWeek(today);
    let totals: Totals = { ...report(root, monday, sunday).summary };
    const file = join(root, path);
    const existing = existsSync(file) ? readFileSync(file, "utf8") : "";
    let wanted = SERIES_MEASURES;
    if (security !== null) {
        totals = { ...totals, ...securityTotals(security) };
        wanted = [...SERIES_MEASURES, ...SECURITY_MEASURES];
    }
    const lines = seriesLines(existing, week, totals, wanted);
    if (lines.length > 0) {
        mkdirSync(dirname(file), { recursive: true });
        const prefix = existing === "" || existing.endsWith("\n") ? "" : "\n";
        appendFileSync(file, `${prefix}${lines.join("\n")}\n`);
    }
    return lines;
}

/** The commits of `git log --numstat --format=@%H -- FILE` that deleted lines of the file: [commit, lines deleted]. */
export function deletions(numstat: string): [string, string][] {
    const found: [string, string][] = [];
    let commit: string | null = null;
    for (const line of numstat.split("\n")) {
        if (line.startsWith("@")) commit = line.slice(1);
        else if (line.trim() !== "" && commit !== null) {
            const removed = line.split("\t")[1] ?? "";
            if (removed !== "0" && removed !== "-")
                found.push([commit, removed]);
        }
    }
    return found;
}

/** The commits of the history of the file that deleted or changed a line: the series is append-only. */
export function seriesFaults(root: string, path: string): string[] {
    const listing = git(root, "log", "--numstat", "--format=@%H", "--", path);
    return deletions(listing ?? "").map(
        ([commit, removed]) =>
            `${path}: commit ${commit.slice(0, 12)} deleted or changed ${removed} line(s); the series is append-only`,
    );
}
