// The weekly readiness report (skills/keeping-readiness/SKILL.md).
//
// Gathers per component what may only fall, compares it with the report committed last
// (`shared/readiness/latest.json`) and says which blocker triggers hold. Output is counts only: the
// repository is public, so no secret, no value and no plan detail is ever written. Reads the platform
// only through `gh` and the Scorecard API; every decision is a function of what it is given, and the
// clock and the readers are parameters.
import { spawnSync } from "../../../core/src/process.ts";
import {
    existsSync,
    mkdirSync,
    readdirSync,
    readFileSync,
    writeFileSync,
} from "node:fs";
import { join } from "node:path";

import {
    capture,
    FileError,
    parseJsonText,
    parseTomlText,
} from "../../../core/src/index.ts";
import { branchFaults, remoteBranches } from "./branches-check.ts";
import { BUDGET_SECONDS, pathFaults, readRuns } from "./critical-path.ts";

export const RED_DAYS = 2;
export const RECENT_DAYS = 7;
const SCORECARD_API = "https://api.securityscorecards.dev/projects/github.com/";
const LIST_FILES: Readonly<Record<string, string>> = {
    "pending.toml": "pending",
    "unframed.toml": "unframed",
    "inspections-pending.toml": "inspections-pending",
    "flaky.toml": "flaky",
    "gaps.toml": "gaps",
};
/** A scheduled workflow whose last run failing is a blocker at once, without the two days. */
const IMMEDIATE: Readonly<Record<string, string>> = {
    Backup: "restore-drill-failed",
};
const SEVERITY: Readonly<Record<string, string>> = {
    "scheduled-failures": "major",
    "old-branches": "major",
    "dead-links": "major",
};
const STATE_DIR = "readiness";
const RECORD_SOURCE = "readiness-report";
const DAY_MS = 86_400_000;
const SKIPPED = new Set([
    "node_modules",
    ".cache",
    "third_party",
    ".claude",
    ".worktrees",
    ".git",
]);

// ---- Typed models --------------------------------------------------------------------

export interface Counts {
    readonly "failed-recent": number;
    readonly "red-over-limit": number;
}
export interface ScorecardCount {
    readonly gaps: number;
    readonly score: number | null;
}
export interface ChecklistCount {
    readonly total: number;
    readonly unmet: number;
    readonly excepted: number;
}
export interface Signals {
    readonly "scheduled-red": readonly string[];
    readonly immediate: readonly string[];
    readonly "commit-moment-over-budget": boolean;
    readonly "secret-finding": boolean;
}
/** The counts of a day, written as JSON as they are. */
export interface Report {
    readonly date: string;
    readonly lists: Readonly<Record<string, Readonly<Record<string, number>>>>;
    readonly "unsatisfied-requirements": Readonly<Record<string, number>>;
    readonly "scheduled-failures": Counts | null;
    readonly "old-branches": number | null;
    readonly "dead-links": number | null;
    readonly scorecard: ScorecardCount | null;
    readonly checklists: Readonly<Record<string, ChecklistCount>>;
    readonly signals: Signals;
}
export interface Blocker {
    readonly trigger: string;
    readonly detail: string;
}
/** A scheduled run as `gh run list --json workflowName,conclusion,createdAt` gives it. */
export interface ScheduledRun {
    readonly workflowName: string;
    readonly conclusion: string;
    readonly createdAt: string;
}
export interface ScheduleState {
    readonly "failed-recent": number;
    readonly red: readonly string[];
    readonly immediate: readonly string[];
}
/** What the Scorecard API returns, of which the report reads the checks and the score. */
export interface Scorecard {
    readonly score?: number;
    readonly checks?: readonly {
        readonly name: string;
        readonly score?: number;
    }[];
}
export interface ChecklistItem {
    readonly id?: string;
    readonly level?: string;
    readonly title?: string;
    readonly verify: string;
    readonly evidence?: string;
    readonly exception?: string;
}
export interface Framework {
    readonly name: string;
    readonly items: readonly ChecklistItem[];
}

function isRecord(value: unknown): value is Record<string, unknown> {
    return value !== null && typeof value === "object" && !Array.isArray(value);
}

function asRecord(
    file: string,
    field: string,
    value: unknown,
): Record<string, unknown> {
    if (!isRecord(value)) throw new FileError(file, field, "is not a table");
    return value;
}

function asNumber(file: string, field: string, value: unknown): number {
    if (typeof value !== "number")
        throw new FileError(file, field, "is not a number");
    return value;
}

function asString(file: string, field: string, value: unknown): string {
    if (typeof value !== "string")
        throw new FileError(file, field, "is not a text");
    return value;
}

function optionalString(
    file: string,
    field: string,
    value: unknown,
): string | undefined {
    return value === undefined || value === null
        ? undefined
        : asString(file, field, value);
}

function numbers(
    file: string,
    field: string,
    value: unknown,
): Record<string, number> {
    const found: Record<string, number> = {};
    for (const [key, n] of Object.entries(asRecord(file, field, value)))
        found[key] = asNumber(file, `${field}.${key}`, n);
    return found;
}

export function severity(key: string): string {
    return SEVERITY[key.split("/")[0] ?? ""] ?? "minor";
}

/** The longest folder of `roots` that holds `path`, else `repository`. */
export function componentOf(path: string, roots: readonly string[]): string {
    let best = "";
    for (const root of roots)
        if (
            (path === root || path.startsWith(`${root}/`)) &&
            root.length > best.length
        )
            best = root;
    return best === "" ? "repository" : best;
}

/** The `monorepo.config_roots` of the `mise.toml` of `root`. */
export function configRoots(root: string): string[] {
    const file = join(root, "mise.toml");
    const parsed = asRecord(
        file,
        "",
        parseTomlText(file, readFileSync(file, "utf8")),
    );
    const monorepo = parsed["monorepo"];
    if (monorepo === undefined) return [];
    const roots = asRecord(file, "monorepo", monorepo)["config_roots"];
    if (roots === undefined) return [];
    if (!Array.isArray(roots))
        throw new FileError(file, "monorepo.config_roots", "is not a list");
    return roots.map((r) => asString(file, "monorepo.config_roots", r));
}

// ---- Sources -------------------------------------------------------------------------

/** The entries of a shrink-only list: every top-level array and every array of tables. */
export function countListFile(name: string, text: string): number {
    let total = 0;
    for (const value of Object.values(
        asRecord(name, "", parseTomlText(name, text)),
    ))
        if (Array.isArray(value)) total += value.length;
    return total;
}

/** {component: {list name: entries}} from {path: text} of the list files found in the tree. */
export function shrinkLists(
    files: Readonly<Record<string, string>>,
    roots: readonly string[],
): Record<string, Record<string, number>> {
    const out: Record<string, Record<string, number>> = {};
    for (const path of Object.keys(files).toSorted()) {
        const name = LIST_FILES[path.split("/").at(-1) ?? ""];
        if (name === undefined) continue;
        const component = componentOf(path, roots);
        const lists = (out[component] ??= {});
        lists[name] =
            (lists[name] ?? 0) + countListFile(path, files[path] ?? "");
    }
    return out;
}

const REQUIREMENT = /^\s*requirement\s+(?:<[^>]*>\s*)?(?!def\b)(\w+)\s*\{/gm;
const SATISFY = /^\s*satisfy\s+(\w+)\s+by\b/gm;

/** {component: n} of requirements of `.sysml` files that no `satisfy` statement names. */
export function unsatisfiedRequirements(
    files: Readonly<Record<string, string>>,
    roots: readonly string[],
): Record<string, number> {
    const out: Record<string, number> = {};
    for (const [path, text] of Object.entries(files)) {
        if (!path.endsWith(".sysml")) continue;
        const satisfied = new Set([...text.matchAll(SATISFY)].map((m) => m[1]));
        const open = [...text.matchAll(REQUIREMENT)].filter(
            (m) => !satisfied.has(m[1]),
        ).length;
        const component = componentOf(path, roots);
        out[component] = (out[component] ?? 0) + open;
    }
    return Object.fromEntries(Object.entries(out).filter(([, n]) => n > 0));
}

function timeOf(text: string): number {
    return Date.parse(text);
}

/** From the scheduled runs of the platform: the failed runs of the last days, the workflows red for more than `redDays`, and the workflows whose last run is one that must never fail. */
export function scheduledFailures(
    runs: readonly ScheduledRun[],
    now: number,
    redDays: number = RED_DAYS,
    recentDays: number = RECENT_DAYS,
): ScheduleState {
    const byWorkflow = new Map<string, ScheduledRun[]>();
    for (const run of runs) {
        const list = byWorkflow.get(run.workflowName) ?? [];
        list.push(run);
        byWorkflow.set(run.workflowName, list);
    }
    let failedRecent = 0;
    const red: string[] = [];
    const immediate: string[] = [];
    for (const name of [...byWorkflow.keys()].toSorted()) {
        const items = (byWorkflow.get(name) ?? []).toSorted((a, b) =>
            a.createdAt < b.createdAt ? 1 : a.createdAt > b.createdAt ? -1 : 0,
        );
        failedRecent += items.filter(
            (r) =>
                r.conclusion === "failure" &&
                now - timeOf(r.createdAt) <= recentDays * DAY_MS,
        ).length;
        const streak: ScheduledRun[] = [];
        for (const run of items) {
            if (run.conclusion === "failure") streak.push(run);
            else if (run.conclusion === "success") break;
        }
        const oldest = streak.at(-1);
        if (oldest !== undefined) {
            if (now - timeOf(oldest.createdAt) > redDays * DAY_MS)
                red.push(name);
            if (name in IMMEDIATE && items[0]?.conclusion === "failure")
                immediate.push(name);
        }
    }
    return { "failed-recent": failedRecent, red, immediate };
}

/** The runs as `gh run list --json workflowName,conclusion,createdAt` prints them. */
export function readScheduledRuns(text: string): ScheduledRun[] {
    const source = "gh run list";
    const parsed = parseJsonText(source, text);
    if (!Array.isArray(parsed))
        throw new FileError(source, "", "is not a list");
    return parsed.map((item: unknown) => {
        const run = asRecord(source, "", item);
        return {
            workflowName: asString(source, "workflowName", run["workflowName"]),
            conclusion: asString(source, "conclusion", run["conclusion"]),
            createdAt: asString(source, "createdAt", run["createdAt"]),
        };
    });
}

/** The count of work branches over their limit, by the check that reports them. */
export function oldBranches(
    branches: readonly { readonly name: string; readonly day: string }[],
    today: string,
): number {
    return branchFaults(branches, today).length;
}

const LYCHEE_ERRORS = /\berrors?\b\D*(\d+)/i;

/** Errors in the summary of the link checker, null when it did not run. */
export function deadLinks(output: string | null): number | null {
    if (output === null) return null;
    for (const line of output.split("\n").toReversed()) {
        const found = LYCHEE_ERRORS.exec(line);
        if (found?.[1] !== undefined) return Number(found[1]);
    }
    return 0;
}

/** Checks of the Scorecard below 10 (a check it cannot apply scores -1) that carry no declared exception; null when the Scorecard was not read. The score is information. */
export function scorecardGaps(
    scorecard: Scorecard | null,
    exceptions: ReadonlySet<string>,
): ScorecardCount | null {
    if (scorecard === null) return null;
    const gaps = (scorecard.checks ?? []).filter((c) => {
        const score = c.score ?? -1;
        return score >= 0 && score < 10 && !exceptions.has(c.name);
    });
    return { gaps: gaps.length, score: scorecard.score ?? null };
}

/** The Scorecard of the API, validated; null when it is not one. */
export function readScorecard(text: string): Scorecard | null {
    let parsed: unknown;
    try {
        parsed = JSON.parse(text);
    } catch {
        return null;
    }
    if (!isRecord(parsed)) return null;
    const checks: { name: string; score?: number }[] = [];
    const listed = parsed["checks"];
    if (Array.isArray(listed))
        for (const item of listed as unknown[]) {
            if (!isRecord(item) || typeof item["name"] !== "string")
                return null;
            const score = item["score"];
            checks.push(
                typeof score === "number"
                    ? { name: item["name"], score }
                    : { name: item["name"] },
            );
        }
    const score = parsed["score"];
    return typeof score === "number" ? { score, checks } : { checks };
}

/** {framework id: framework} from the TOML files of the checklist folder. */
export function readChecklists(directory: string): Record<string, Framework> {
    const out: Record<string, Framework> = {};
    for (const name of readdirSync(directory)
        .filter((n) => n.endsWith(".toml"))
        .toSorted()) {
        const file = join(directory, name);
        const data = asRecord(
            file,
            "",
            parseTomlText(file, readFileSync(file, "utf8")),
        );
        const framework = asRecord(file, "framework", data["framework"]);
        const items = data["item"] ?? [];
        if (!Array.isArray(items))
            throw new FileError(file, "item", "is not a list");
        out[asString(file, "framework.id", framework["id"])] = {
            name: asString(file, "framework.name", framework["name"]),
            items: items.map((raw: unknown, at) => {
                const field = `item[${String(at)}]`;
                const item = asRecord(file, field, raw);
                const id = optionalString(file, `${field}.id`, item["id"]);
                const level = optionalString(
                    file,
                    `${field}.level`,
                    item["level"],
                );
                const title = optionalString(
                    file,
                    `${field}.title`,
                    item["title"],
                );
                const evidence = optionalString(
                    file,
                    `${field}.evidence`,
                    item["evidence"],
                );
                const exception = optionalString(
                    file,
                    `${field}.exception`,
                    item["exception"],
                );
                return {
                    ...(id === undefined ? {} : { id }),
                    ...(level === undefined ? {} : { level }),
                    ...(title === undefined ? {} : { title }),
                    verify: asString(file, `${field}.verify`, item["verify"]),
                    ...(evidence === undefined ? {} : { evidence }),
                    ...(exception === undefined ? {} : { exception }),
                };
            }),
        };
    }
    return out;
}

function* walk(directory: string): Generator<string[]> {
    for (const entry of readdirSync(directory, { withFileTypes: true })) {
        if (SKIPPED.has(entry.name) || entry.name.startsWith("bazel-"))
            continue;
        if (entry.isDirectory())
            for (const rest of walk(join(directory, entry.name)))
                yield [entry.name, ...rest];
        else yield [entry.name];
    }
}

/** The names of the tasks of the monorepo: those of every mise.toml and the extensionless files under a `mise-tasks` folder, named by their path. */
export function taskNames(root: string): Set<string> {
    const names = new Set<string>();
    for (const parts of walk(root)) {
        const name = parts.at(-1) ?? "";
        const path = join(root, ...parts);
        if (name === "mise.toml") {
            const tasks = asRecord(
                path,
                "",
                parseTomlText(path, readFileSync(path, "utf8")),
            )["tasks"];
            if (tasks !== undefined)
                for (const task of Object.keys(asRecord(path, "tasks", tasks)))
                    names.add(task);
        } else if (
            parts.length >= 3 &&
            parts.at(-3) === "mise-tasks" &&
            !name.includes(".")
        )
            names.add(`${parts.at(-2) ?? ""}:${name}`);
    }
    return names;
}

/** [met, excepted]: an exception is a declared reason and counts as met, apart. */
export function itemMet(
    item: ChecklistItem,
    root: string,
    tasks: ReadonlySet<string>,
    scorecard: Scorecard | null,
): [boolean, boolean] {
    if (item.exception !== undefined && item.exception !== "")
        return [true, true];
    const at = item.verify.indexOf(":");
    const kind = at < 0 ? item.verify : item.verify.slice(0, at);
    const name = at < 0 ? "" : item.verify.slice(at + 1);
    if (kind === "auto") return [tasks.has(name), false];
    if (kind === "scorecard") {
        const found = (scorecard?.checks ?? []).find((c) => c.name === name);
        return [
            found !== undefined && [10, -1].includes(found.score ?? -1),
            false,
        ];
    }
    const evidence = item.evidence;
    return [
        evidence !== undefined &&
            evidence !== "" &&
            existsSync(join(root, evidence)),
        false,
    ];
}

/** {framework: {total, unmet, excepted}}; an unanswered item is unmet. */
export function checklistCounts(
    checklists: Readonly<Record<string, Framework>>,
    root: string,
    tasks: ReadonlySet<string>,
    scorecard: Scorecard | null,
): Record<string, ChecklistCount> {
    const out: Record<string, ChecklistCount> = {};
    for (const id of Object.keys(checklists).toSorted()) {
        const framework = checklists[id];
        let unmet = 0;
        let excepted = 0;
        for (const item of framework?.items ?? []) {
            const [met, byException] = itemMet(item, root, tasks, scorecard);
            if (!met) unmet += 1;
            if (byException) excepted += 1;
        }
        out[id] = { total: framework?.items.length ?? 0, unmet, excepted };
    }
    return out;
}

/** What is wrong with the committed checklists: a repeated id, a missing field, an unknown way to verify, a task or a path that does not exist. */
export function checklistFaults(
    checklists: Readonly<Record<string, Framework>>,
    tasks: ReadonlySet<string>,
    exists: (path: string) => boolean,
): string[] {
    const faults: string[] = [];
    for (const [id, framework] of Object.entries(checklists)) {
        const ids = framework.items.map((i) => i.id);
        if (ids.length !== new Set(ids).size)
            faults.push(`${id}: an id is repeated`);
        for (const item of framework.items) {
            const at = item.verify.indexOf(":");
            const kind = at < 0 ? item.verify : item.verify.slice(0, at);
            const name = at < 0 ? "" : item.verify.slice(at + 1);
            if (!item.id || !item.level || !item.title)
                faults.push(
                    `${id} ${item.id ?? ""}: id, level and title are needed`,
                );
            if (!["auto", "scorecard", "manual"].includes(kind))
                faults.push(`${id} ${item.id ?? ""}: unknown way to verify`);
            if (kind === "auto" && !tasks.has(name))
                faults.push(`${id} ${item.id ?? ""}: no task ${name}`);
            if (kind === "manual" && item.evidence && !exists(item.evidence))
                faults.push(`${id} ${item.id ?? ""}: no path ${item.evidence}`);
        }
    }
    return faults;
}

// ---- The report and its comparison ---------------------------------------------------

export interface ReportInputs {
    readonly today: string;
    readonly lists: Report["lists"];
    readonly unsatisfied: Report["unsatisfied-requirements"];
    readonly schedule: ScheduleState | null;
    readonly branches: number | null;
    readonly links: number | null;
    readonly scorecard: ScorecardCount | null;
    readonly checklists: Report["checklists"];
    readonly critical: boolean;
    readonly secrets: boolean;
}

/** The counts of the day. */
export function buildReport(input: ReportInputs): Report {
    const { schedule } = input;
    return {
        date: input.today,
        lists: input.lists,
        "unsatisfied-requirements": input.unsatisfied,
        "scheduled-failures":
            schedule === null
                ? null
                : {
                      "failed-recent": schedule["failed-recent"],
                      "red-over-limit": schedule.red.length,
                  },
        "old-branches": input.branches,
        "dead-links": input.links,
        scorecard: input.scorecard,
        checklists: input.checklists,
        signals: {
            "scheduled-red": schedule === null ? [] : schedule.red,
            immediate: schedule === null ? [] : schedule.immediate,
            "commit-moment-over-budget": input.critical,
            "secret-finding": input.secrets,
        },
    };
}

/** The counts that may only fall, each under a stable key; a source not read is absent. */
export function flatten(report: Report): Record<string, number> {
    const out: Record<string, number> = {};
    for (const [component, lists] of Object.entries(report.lists))
        for (const [name, n] of Object.entries(lists))
            out[`list/${component}/${name}`] = n;
    for (const [component, n] of Object.entries(
        report["unsatisfied-requirements"],
    ))
        out[`unsatisfied-requirements/${component}`] = n;
    const schedule = report["scheduled-failures"];
    if (schedule !== null) {
        out["scheduled-failures/failed-recent"] = schedule["failed-recent"];
        out["scheduled-failures/red-over-limit"] = schedule["red-over-limit"];
    }
    for (const key of ["old-branches", "dead-links"] as const) {
        const n = report[key];
        if (n !== null) out[key] = n;
    }
    if (report.scorecard !== null)
        out["scorecard/gaps"] = report.scorecard.gaps;
    for (const [id, c] of Object.entries(report.checklists))
        out[`checklist/${id}`] = c.unmet;
    return out;
}

export interface Grown {
    readonly count: string;
    readonly before: number;
    readonly now: number;
}

/** The keys whose count is above the committed report's. A framework that gained items is not charged for them: its unmet count is reduced by the items added. */
export function grownCounts(previous: Report | null, report: Report): Grown[] {
    if (previous === null) return [];
    const before = flatten(previous);
    const grown: Grown[] = [];
    for (const [key, now] of Object.entries(flatten(report)).toSorted(
        ([a], [b]) => (a < b ? -1 : a > b ? 1 : 0),
    )) {
        const was = before[key];
        if (was === undefined) continue;
        let allowance = 0;
        if (key.startsWith("checklist/")) {
            const id = key.slice("checklist/".length);
            const old = previous.checklists[id];
            const current = report.checklists[id];
            if (old !== undefined && current !== undefined)
                allowance = Math.max(0, current.total - old.total);
        }
        if (now - allowance > was) grown.push({ count: key, before: was, now });
    }
    return grown;
}

/** Each trigger that holds, with a detail made of names and numbers only. */
export function blockers(report: Report, previous: Report | null): Blocker[] {
    const found: Blocker[] = [];
    const signals = report.signals;
    for (const name of signals["scheduled-red"])
        found.push({
            trigger: "scheduled-run-red-over-two-days",
            detail: name,
        });
    for (const name of signals.immediate)
        found.push({ trigger: IMMEDIATE[name] ?? name, detail: name });
    if (signals["commit-moment-over-budget"])
        found.push({
            trigger: "commit-moment-over-budget",
            detail: `above ${String(BUDGET_SECONDS)} s`,
        });
    for (const grown of grownCounts(previous, report))
        found.push({
            trigger: "shrink-only-count-grew",
            detail: `${grown.count} ${String(grown.before)} to ${String(grown.now)}`,
        });
    if (signals["secret-finding"])
        found.push({
            trigger: "secret-finding",
            detail: "the secret scan failed",
        });
    return found;
}

/** Counts only. A table per source, then the blockers and the state of the freeze. */
export function renderMarkdown(
    report: Report,
    found: readonly Blocker[],
): string {
    const lines = [
        "<!-- Generated by mise run readiness:report; never edit by hand. -->",
        `# Readiness report of ${report.date}`,
        "",
        `Freeze: ${found.length > 0 ? "ON, stabilisation only" : "off"}. Blockers open: ${String(found.length)}.`,
        "",
        "## Blockers",
        "",
        ...(found.length > 0
            ? found.map((b) => `- ${b.trigger}: ${b.detail}`)
            : ["- none"]),
        "",
        "## Counts that may only fall",
        "",
        "| Count | Severity | Now |",
        "| --- | --- | --- |",
        ...Object.entries(flatten(report)).map(
            ([key, n]) => `| ${key} | ${severity(key)} | ${String(n)} |`,
        ),
        "",
        "## Frameworks",
        "",
        "| Framework | Items | Unmet | By exception |",
        "| --- | --- | --- | --- |",
        ...Object.entries(report.checklists).map(
            ([id, c]) =>
                `| ${id} | ${String(c.total)} | ${String(c.unmet)} | ${String(c.excepted)} |`,
        ),
    ];
    if (report.scorecard !== null)
        lines.push(
            "",
            `Scorecard score (information, never a target): ${String(report.scorecard.score)}.`,
        );
    const notRead = (
        [
            "scheduled-failures",
            "old-branches",
            "dead-links",
            "scorecard",
        ] as const
    ).filter((k) => report[k] === null);
    if (notRead.length > 0)
        lines.push("", `Not read this time: ${notRead.join(", ")}.`);
    return `${lines.join("\n")}\n`;
}

// ---- Readers of the outside ----------------------------------------------------------

/** [exit code, stdout and stderr] of a program, or [null, null] when it cannot start. */
export function runText(
    program: string,
    args: readonly string[],
    cwd: string,
): [number | null, string | null] {
    const done = spawnSync(program, [...args], { cwd, encoding: "utf8" });
    if (done.error !== undefined) return [null, null];
    return [done.status, `${done.stdout}${done.stderr}`];
}

function tracked(root: string): Record<string, string> {
    const wanted = [...Object.keys(LIST_FILES), ".sysml"];
    const files: Record<string, string> = {};
    for (const name of capture("git", ["-C", root, "ls-files", "-z"]).split(
        "\0",
    )) {
        if (
            name === "" ||
            !wanted.some((w) => name.endsWith(w)) ||
            name.includes("third_party/")
        )
            continue;
        try {
            files[name] = readFileSync(join(root, name), "utf8");
        } catch {
            continue;
        }
    }
    return files;
}

async function fetchScorecard(repository: string): Promise<Scorecard | null> {
    try {
        const response = await fetch(SCORECARD_API + repository, {
            signal: AbortSignal.timeout(30_000),
        });
        return response.ok ? readScorecard(await response.text()) : null;
    } catch {
        return null;
    }
}

/** The counts of `today` from the repository at `root` and, unless `offline`, from the platform. */
export async function gather(
    root: string,
    today: string,
    offline: boolean,
): Promise<Report> {
    const roots = configRoots(root);
    const [year, month, day] = today.split("-").map(Number);
    const now = Date.UTC(
        year ?? 1970,
        (month ?? 1) - 1,
        day ?? 1,
        23,
        59,
        59,
        999,
    );
    const files = tracked(root);
    const checklists = readChecklists(join(root, "shared/standards/readiness"));
    const scorecard = offline
        ? null
        : await fetchScorecard("cocreiamo/cocreiamo");
    let schedule: ScheduleState | null = null;
    if (!offline) {
        const [code, out] = runText(
            "gh",
            [
                "run",
                "list",
                "--event",
                "schedule",
                "--limit",
                "300",
                "--json",
                "workflowName,conclusion,createdAt",
            ],
            root,
        );
        if (code === 0 && out !== null)
            schedule = scheduledFailures(readScheduledRuns(out), now);
    }
    const [linkCode, linkOut] = offline
        ? [null, null]
        : runText("mise", ["run", "links:check"], root);
    const [secretCode] = offline
        ? [null]
        : runText(join(root, "shared/mise-tasks/secrets/check"), ["."], root);
    let critical = false;
    if (!offline)
        try {
            critical =
                pathFaults(readRuns("ci.yml", "main", 10), BUDGET_SECONDS)
                    .length > 0;
        } catch {
            critical = false;
        }
    const exceptions = new Set(
        Object.values(checklists).flatMap((f) =>
            f.items.flatMap((i) =>
                i.exception && i.verify.startsWith("scorecard:")
                    ? [i.verify.slice("scorecard:".length)]
                    : [],
            ),
        ),
    );
    return buildReport({
        today,
        lists: shrinkLists(files, roots),
        unsatisfied: unsatisfiedRequirements(files, roots),
        schedule,
        branches: oldBranches(remoteBranches(root), today),
        links: linkCode === null ? null : deadLinks(linkOut),
        scorecard: scorecardGaps(scorecard, exceptions),
        checklists: checklistCounts(
            checklists,
            root,
            taskNames(root),
            scorecard,
        ),
        critical,
        secrets: secretCode !== null && secretCode !== 0,
    });
}

// ---- The files and the work record ---------------------------------------------------

function readCounts(file: string, value: unknown, field: string): Counts {
    const table = asRecord(file, field, value);
    return {
        "failed-recent": asNumber(
            file,
            `${field}.failed-recent`,
            table["failed-recent"],
        ),
        "red-over-limit": asNumber(
            file,
            `${field}.red-over-limit`,
            table["red-over-limit"],
        ),
    };
}

function nullableNumber(
    file: string,
    field: string,
    value: unknown,
): number | null {
    return value === null ? null : asNumber(file, field, value);
}

function strings(file: string, field: string, value: unknown): string[] {
    if (!Array.isArray(value))
        throw new FileError(file, field, "is not a list");
    return value.map((v: unknown) => asString(file, field, v));
}

/** A report from its JSON text, validated. */
export function readReport(file: string, text: string): Report {
    const body = asRecord(file, "", parseJsonText(file, text));
    const lists: Record<string, Record<string, number>> = {};
    for (const [component, value] of Object.entries(
        asRecord(file, "lists", body["lists"]),
    ))
        lists[component] = numbers(file, `lists.${component}`, value);
    const checklists: Record<string, ChecklistCount> = {};
    for (const [id, value] of Object.entries(
        asRecord(file, "checklists", body["checklists"]),
    )) {
        const c = asRecord(file, `checklists.${id}`, value);
        checklists[id] = {
            total: asNumber(file, `checklists.${id}.total`, c["total"]),
            unmet: asNumber(file, `checklists.${id}.unmet`, c["unmet"]),
            excepted: asNumber(
                file,
                `checklists.${id}.excepted`,
                c["excepted"],
            ),
        };
    }
    const signals = asRecord(file, "signals", body["signals"]);
    const card = body["scorecard"];
    let scorecard: ScorecardCount | null = null;
    if (card !== null) {
        const table = asRecord(file, "scorecard", card);
        scorecard = {
            gaps: asNumber(file, "scorecard.gaps", table["gaps"]),
            score: nullableNumber(file, "scorecard.score", table["score"]),
        };
    }
    const schedule = body["scheduled-failures"];
    return {
        date: asString(file, "date", body["date"]),
        lists,
        "unsatisfied-requirements": numbers(
            file,
            "unsatisfied-requirements",
            body["unsatisfied-requirements"],
        ),
        "scheduled-failures":
            schedule === null
                ? null
                : readCounts(file, schedule, "scheduled-failures"),
        "old-branches": nullableNumber(
            file,
            "old-branches",
            body["old-branches"],
        ),
        "dead-links": nullableNumber(file, "dead-links", body["dead-links"]),
        scorecard,
        checklists,
        signals: {
            "scheduled-red": strings(
                file,
                "signals.scheduled-red",
                signals["scheduled-red"],
            ),
            immediate: strings(file, "signals.immediate", signals["immediate"]),
            "commit-moment-over-budget":
                signals["commit-moment-over-budget"] === true,
            "secret-finding": signals["secret-finding"] === true,
        },
    };
}

/** The report committed last, or null when there is none. */
export function readPrevious(root: string): Report | null {
    const path = join(root, "shared", STATE_DIR, "latest.json");
    return existsSync(path)
        ? readReport(path, readFileSync(path, "utf8"))
        : null;
}

export function toJson(report: Report): string {
    return `${JSON.stringify(
        {
            _generated:
                "Generated by mise run readiness:report; never edit by hand.",
            ...report,
        },
        null,
        2,
    )}\n`;
}

/** The text of the one work record. An existing record keeps its created day and its log, and gets a line and the new counts. */
export function workRecord(
    today: string,
    found: readonly Blocker[],
    markdown: string,
    existing: string | null = null,
): string {
    const who = "platform / readiness-report (none)";
    const line = `- ${today}, ${who}: the weekly report, ${String(found.length)} blocker(s).`;
    const log =
        existing !== null && existing.includes("## Log")
            ? `${existing.split("## Log").slice(1).join("## Log").trim()}\n`
            : "";
    let created = today;
    if (existing !== null)
        created =
            /^created: "(\d{4}-\d{2}-\d{2})"/m.exec(existing)?.[1] ?? created;
    const counts = markdown
        .slice(markdown.indexOf("\n") + 1)
        .replace("# ", "## ");
    return (
        "---\n" +
        "type: work-item\n" +
        "state: open\n" +
        "owner: platform\n" +
        `author: ${who} from shared\n` +
        `created: "${created}"\n` +
        `priority: ${found.length > 0 ? "high" : "normal"}\n` +
        `source: ${RECORD_SOURCE}\n` +
        "satisfies: none\n" +
        'satisfies-reason: "a standing report: it gathers the counts of the gaps and satisfies no requirement by itself"\n' +
        "outcome: record\n" +
        "---\n\n" +
        "# The weekly readiness report\n\n" +
        "## Description\n\n" +
        "One record, updated each week by the readiness workflow: every count that may only fall, " +
        "the blockers that hold, and whether the freeze is on (skills/keeping-readiness/SKILL.md). " +
        "Counts only. A gap leaves it when its count reaches zero.\n\n" +
        `${counts}\n` +
        "## Log\n\n" +
        `${log}${line}\n`
    ).replaceAll("\n\n\n", "\n\n");
}

function existingRecord(root: string): [string, string] | null {
    const directory = join(root, "work");
    for (const name of readdirSync(directory)
        .filter((n) => n.endsWith(".md"))
        .toSorted()) {
        const text = readFileSync(join(directory, name), "utf8");
        if (
            new RegExp(`^source: ${RECORD_SOURCE}$`, "m").test(text) &&
            /^state: (open|in-progress)$/m.test(text)
        )
            return [join(directory, name), text];
    }
    return null;
}

/** Writes latest.json, latest.md and the work record; returns the path of the record. */
export function writeAll(
    root: string,
    today: string,
    report: Report,
    found: readonly Blocker[],
    markdown: string,
): string {
    const state = join(root, "shared", STATE_DIR);
    mkdirSync(state, { recursive: true });
    writeFileSync(join(state, "latest.json"), toJson(report));
    writeFileSync(join(state, "latest.md"), markdown);
    const existing = existingRecord(root);
    const path =
        existing?.[0] ?? join(root, "work", `${today}-readiness-report.md`);
    writeFileSync(
        path,
        workRecord(today, found, markdown, existing?.[1] ?? null),
    );
    return path;
}
