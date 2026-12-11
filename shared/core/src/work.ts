// Work records, the claim and the trailer of authorship (principles/working-modes.md, memory/README.md).
// The decisions are functions of the text they are given; git and the files are touched only by
// `claim`, `readRecords` and `indexIsTracked`. Nothing here forces a push or deletes a branch.
import { spawnSync } from "./process.ts";
import { readdirSync, readFileSync, writeFileSync } from "node:fs";
import { basename, join } from "node:path";

import { capture } from "./exec.ts";

export const TYPES = [
    "work-item",
    "problem-report",
    "change-request",
    "decision-request",
    "incident",
    "discussion",
] as const;
export const STATES = [
    "in-progress",
    "open",
    "future",
    "done",
    "dropped",
] as const;
export const PRIORITIES = ["high", "normal", "low"] as const;
export const OUTCOMES = ["change", "record"] as const;
/** The cost of delay of a record (Weighted Shortest Job First): three weights of the delay and the size of the job. */
export const COST_OF_DELAY = [
    "value",
    "time-criticality",
    "risk-reduction",
    "size",
] as const;
/** The only numbers a weight or a size takes: a relative estimate, never a measure. */
export const COST_OF_DELAY_SCALE = [1, 2, 3, 5, 8, 13, 20] as const;
/** The states of a record still to be done: the ones that carry their cost of delay. */
export const LIVE_STATES = ["in-progress", "open", "future"] as const;
export type CostOfDelay = Readonly<
    Record<(typeof COST_OF_DELAY)[number], (typeof COST_OF_DELAY_SCALE)[number]>
>;
export const REQUIRED = [
    "type",
    "state",
    "owner",
    "author",
    "created",
] as const;
export const OPTIONAL = [
    "assignee",
    "links",
    "touches",
    "priority",
    "outcome",
    "target",
    "satisfies",
    "satisfies-reason",
    "due",
    "every",
    "source",
    "scope",
    "integration",
    ...COST_OF_DELAY,
] as const;
export const EXPORTED = ["id", "title", "closed", "origin", "labels"] as const;
export const LISTS = ["links", "touches", "labels"] as const;

export type WorkType = (typeof TYPES)[number];
export type WorkState = (typeof STATES)[number];

const SLUG = "[a-z0-9]+(-[a-z0-9]+)*";
const STEM = new RegExp(`^(\\d{4}-\\d{2}-\\d{2})-${SLUG}$`);
const DATE = /^\d{4}-\d{2}-\d{2}$/;
const WHO = `${SLUG} / [A-Za-z0-9._-]+ \\([a-z0-9.-]+\\)`;
const ASSISTED = `${SLUG} \\([a-z0-9.-]+\\)`;
const ASSIGNEE = new RegExp(`^${WHO}$`);
const TRAILERS = [
    new RegExp(`^Authored-By: ${WHO}$`),
    new RegExp(`^Assisted-By: ${ASSISTED}$`),
];

export const BRANCH_PREFIX = "work/";
export const REMOTE = "origin";

// ---- Front matter ------------------------------------------------------------------

/** A field of the front matter: a scalar, a list of scalars, or null. */
export type FieldValue = string | null | FieldValue[];
export type Fields = Record<string, FieldValue>;

function scalar(raw: string): FieldValue {
    const value = raw.trim();
    if (value === "null" || value === "~") return null;
    if (value.startsWith("[")) {
        const inner = value.slice(1, -1).trim();
        const items = inner.match(/"(?:[^"\\]|\\.)*"|[^,\s][^,]*/g) ?? [];
        return items.map(scalar);
    }
    if (value.startsWith('"')) return JSON.parse(value) as string;
    return value;
}

/** The fields and the body of a record, or null when there is no front matter. A field is a scalar, a list (`[a, b]`, the same wrapped over lines by the formatter, or `key:` then `  - item` lines) or null; an empty `key:` is the empty string. */
export function parse(source: string): { fields: Fields; body: string } | null {
    const match = /^---\n([\s\S]*?)\n---\n([\s\S]*)/.exec(source);
    if (match === null) return null;
    const fields: Fields = {};
    let key: string | null = null;
    let wrapped: string[] | null = null;
    for (const line of (match[1] ?? "").split(/\r?\n/)) {
        if (wrapped !== null && key !== null) {
            wrapped.push(line.trim());
            if (line.trim().endsWith("]")) {
                fields[key] = scalar(wrapped.join(" "));
                wrapped = null;
            }
        } else if (key !== null && fields[key] === "" && line.trim() === "[") {
            wrapped = ["["];
        } else if (line.startsWith("  - ") && key !== null) {
            const current = fields[key];
            const list: FieldValue[] = Array.isArray(current) ? current : [];
            list.push(scalar(line.slice(4)));
            fields[key] = list;
        } else if (line.includes(":") && !line.startsWith(" ")) {
            const at = line.indexOf(":");
            key = line.slice(0, at);
            const value = line.slice(at + 1);
            fields[key] = value.trim() !== "" ? scalar(value) : "";
        }
    }
    return { fields, body: match[2] ?? "" };
}

/** The text of a field when it is a non-empty scalar, else undefined. */
export function text(fields: Fields, key: string): string | undefined {
    const value = fields[key];
    return typeof value === "string" && value !== "" ? value : undefined;
}

// ---- Dates and recurrence ------------------------------------------------------------

const ISO_EVERY = /^P(?:(\d+)Y)?(?:(\d+)M)?(?:(\d+)W)?(?:(\d+)D)?$/;
const SIMPLE_EVERY = /^(\d+) ?(day|week|month|year)s?$/;

export interface Every {
    readonly months: number;
    readonly days: number;
}

/** The months and days of a recurrence: an ISO 8601 duration of years, months, weeks and days (`P3M`, `P1Y`, `P2W`) or a simple form (`3 months`, `1 year`, `10 days`); null when it is neither or lasts no time. */
export function parseEvery(input: unknown): Every | null {
    const value = String(input).trim();
    let result: Every;
    const iso = ISO_EVERY.exec(value);
    const simple = SIMPLE_EVERY.exec(value);
    if (iso !== null && value !== "P") {
        const [years, months, weeks, days] = [1, 2, 3, 4].map((i) =>
            Number(iso[i] ?? 0),
        ) as [number, number, number, number];
        result = { months: 12 * years + months, days: 7 * weeks + days };
    } else if (simple !== null) {
        const count = Number(simple[1]);
        switch (simple[2]) {
            case "day":
                result = { months: 0, days: count };
                break;
            case "week":
                result = { months: 0, days: 7 * count };
                break;
            case "month":
                result = { months: count, days: 0 };
                break;
            default:
                result = { months: 12 * count, days: 0 };
        }
    } else {
        return null;
    }
    return result.months === 0 && result.days === 0 ? null : result;
}

/** A calendar day, held as UTC midnight. */
export function dayOf(value: unknown): Date | null {
    if (typeof value !== "string" || !DATE.test(value)) return null;
    const date = new Date(`${value}T00:00:00Z`);
    return Number.isNaN(date.getTime()) || isoDay(date) !== value ? null : date;
}

export function isoDay(date: Date): string {
    return date.toISOString().slice(0, 10);
}

/** The date `every` after `day`; a month shorter than the day takes its last day. */
export function addEvery(day: Date, every: unknown): Date {
    const parsed = parseEvery(every);
    if (parsed === null) throw new Error(`not a recurrence: ${String(every)}`);
    const total = day.getUTCFullYear() * 12 + day.getUTCMonth() + parsed.months;
    const year = Math.floor(total / 12);
    const month = total % 12;
    const last = new Date(Date.UTC(year, month + 1, 0)).getUTCDate();
    const result = new Date(
        Date.UTC(year, month, Math.min(day.getUTCDate(), last)),
    );
    result.setUTCDate(result.getUTCDate() + parsed.days);
    return result;
}

/** A lower-case slug of a title, cut at a word boundary. */
export function titleSlug(title: string, limit = 60): string {
    let slug = title
        .toLowerCase()
        .replace(/[^a-z0-9]+/g, "-")
        .replace(/^-+|-+$/g, "");
    if (slug.length > limit) {
        slug = slug.slice(0, limit);
        const cut = slug.lastIndexOf("-");
        slug = cut >= 0 ? slug.slice(0, cut) : slug;
    }
    return slug === "" ? "item" : slug;
}

export interface NewRecord {
    readonly kind: string;
    readonly owner: string;
    readonly author: string;
    readonly created: string;
    readonly title: string;
    readonly description: string;
    readonly due?: string | undefined;
    readonly every?: string | undefined;
    readonly source?: string | undefined;
    readonly priority?: string;
    readonly costOfDelay: CostOfDelay;
    readonly evidence?: string | undefined;
    readonly reason: string;
    readonly note: string;
}

/** The text of a new open record, with the sections `recordFaults` requires. */
export function recordText(r: NewRecord): string {
    const head = [
        "---",
        `type: ${r.kind}`,
        "state: open",
        `owner: ${r.owner}`,
        `author: ${r.author}`,
        `created: "${r.created}"`,
        `priority: ${r.priority ?? "normal"}`,
        "satisfies: none",
        `satisfies-reason: ${JSON.stringify(r.reason)}`,
        ...COST_OF_DELAY.map((key) => `${key}: ${r.costOfDelay[key]}`),
    ];
    for (const [key, value] of [
        ["due", r.due],
        ["every", r.every],
        ["source", r.source],
    ] as const) {
        if (value) head.push(`${key}: ${JSON.stringify(String(value))}`);
    }
    head.push("links: []", "touches: []", "---", "", `# ${r.title}`, "");
    const body = ["## Description", "", r.description.trim(), ""];
    if (r.kind === "problem-report")
        body.push(
            "## Evidence",
            "",
            (r.evidence ?? "No evidence recorded.").trim(),
            "",
        );
    body.push("## Log", "", `- ${r.created}T00:00Z ${r.note}`);
    return `${[...head, ...body].join("\n")}\n`;
}

/** The text of the section `## name` of a record body, or an empty string. */
export function section(body: string, name: string): string {
    const escaped = name.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
    const found = new RegExp(
        `^## ${escaped}\\n\\n([\\s\\S]*?)(?=^## |(?![\\s\\S]))`,
        "m",
    ).exec(body);
    return found === null ? "" : (found[1] ?? "").trim();
}

// ---- The records ------------------------------------------------------------------

const quoted = (value: unknown): string => `'${String(value)}'`;
const listOf = (values: readonly string[]): string =>
    `(${values.map(quoted).join(", ")})`;

/** The faults of one work record whose file is `<stem>.md`. */
export function recordFaults(stem: string, content: string): string[] {
    const named = STEM.exec(stem);
    if (named === null)
        return [
            `${stem}.md: the name is not <yyyy-mm-dd>-<slug> in lower case`,
        ];
    const parsed = parse(content);
    if (parsed === null) return [`${stem}.md: no front matter`];
    const { fields, body } = parsed;
    const has = (key: string): boolean => {
        const v = fields[key];
        return (
            v !== undefined &&
            v !== null &&
            v !== "" &&
            !(Array.isArray(v) && v.length === 0)
        );
    };
    const faults: string[] = [];
    for (const key of REQUIRED)
        if (!has(key)) faults.push(`${stem}.md: missing ${key}`);
    const known: readonly string[] = [...REQUIRED, ...OPTIONAL, ...EXPORTED];
    for (const key of Object.keys(fields))
        if (!known.includes(key))
            faults.push(`${stem}.md: unknown field ${key}`);
    const type = text(fields, "type");
    const state = text(fields, "state");
    if (type !== undefined && !(TYPES as readonly string[]).includes(type))
        faults.push(
            `${stem}.md: type ${quoted(type)} is not one of ${listOf(TYPES)}`,
        );
    if (state !== undefined && !(STATES as readonly string[]).includes(state))
        faults.push(
            `${stem}.md: state ${quoted(state)} is not one of ${listOf(STATES)}`,
        );
    const created = text(fields, "created");
    if (created !== undefined && (!DATE.test(created) || created !== named[1]))
        faults.push(
            `${stem}.md: created ${quoted(created)} is not the date of the name`,
        );
    const priority = text(fields, "priority");
    if (
        priority !== undefined &&
        !(PRIORITIES as readonly string[]).includes(priority)
    )
        faults.push(
            `${stem}.md: priority ${quoted(priority)} is not one of ${listOf(PRIORITIES)}`,
        );
    faults.push(...costOfDelayFaults(stem, fields));
    const outcome = text(fields, "outcome");
    if (
        outcome !== undefined &&
        !(OUTCOMES as readonly string[]).includes(outcome)
    )
        faults.push(
            `${stem}.md: outcome ${quoted(outcome)} is not one of ${listOf(OUTCOMES)}`,
        );
    for (const key of LISTS) {
        const value = fields[key] ?? [];
        if (!Array.isArray(value) || !value.every((v) => typeof v === "string"))
            faults.push(`${stem}.md: ${key} is not a list of strings`);
    }
    const due = text(fields, "due");
    if (due !== undefined && dayOf(due) === null)
        faults.push(`${stem}.md: due ${quoted(due)} is not a date yyyy-mm-dd`);
    const every = text(fields, "every");
    if (every !== undefined) {
        if (parseEvery(every) === null)
            faults.push(
                `${stem}.md: every ${quoted(every)} is not an ISO 8601 duration (P3M) or a form like \`3 months\``,
            );
        if (due === undefined)
            faults.push(`${stem}.md: every needs a due date to count from`);
    }
    if ("source" in fields && String(fields["source"] ?? "").trim() === "")
        faults.push(`${stem}.md: source is empty`);
    const assignee = text(fields, "assignee") ?? "";
    if (state === "in-progress" && !ASSIGNEE.test(assignee))
        faults.push(
            `${stem}.md: in progress needs an assignee as <agent> / <instance> (<model>)`,
        );
    if ((state === "open" || state === "future") && assignee !== "")
        faults.push(`${stem}.md: a record that is ${state} has no assignee`);
    if ("integration" in fields) {
        if (type !== "problem-report")
            faults.push(`${stem}.md: integration belongs to a problem report`);
        if (
            !new RegExp(`^${SLUG}/${SLUG}$`).test(String(fields["integration"]))
        )
            faults.push(
                `${stem}.md: integration ${quoted(fields["integration"])} is not <folder>/<interface>`,
            );
        if (section(body, "Interface") === "")
            faults.push(
                `${stem}.md: integration needs a non-empty section ## Interface`,
            );
    }
    if (!("origin" in fields)) {
        const headings = body.split(/\r?\n/).filter((l) => l.startsWith("## "));
        const needed = ["## Description"];
        if (type === "problem-report") needed.push("## Evidence");
        for (const h of [...needed, "## Log"])
            if (!headings.includes(h))
                faults.push(`${stem}.md: missing section ${h}`);
        if (headings.includes("## Log") && headings.at(-1) !== "## Log")
            faults.push(`${stem}.md: the Log is the last section`);
    }
    return faults;
}

export type RecordText = readonly [stem: string, text: string];

/** The records of work/ (not README.md, not INDEX.md). */
export function readRecords(root: string): RecordText[] {
    const directory = join(root, "work");
    return readdirSync(directory)
        .filter((name) => name.endsWith(".md"))
        .map((name) => name.slice(0, -3))
        .filter((stem) => stem !== "README" && stem !== "INDEX")
        .toSorted()
        .map((stem): RecordText => [
            stem,
            readFileSync(join(directory, `${stem}.md`), "utf8"),
        ]);
}

export function recordsFaults(records: readonly RecordText[]): string[] {
    return records.flatMap(([stem, content]) => recordFaults(stem, content));
}

// ---- The cost of delay --------------------------------------------------------------

const onScale = (value: FieldValue | undefined): boolean =>
    typeof value === "string" &&
    (COST_OF_DELAY_SCALE as readonly number[]).includes(Number(value)) &&
    String(Number(value)) === value;

/** The faults of the cost of delay of one record: a record still to be done carries all four numbers, and every number is on the scale. */
export function costOfDelayFaults(stem: string, fields: Fields): string[] {
    const live = (LIVE_STATES as readonly string[]).includes(
        String(fields["state"]),
    );
    const faults: string[] = [];
    for (const key of COST_OF_DELAY) {
        const value = fields[key];
        if (value === undefined || value === null || value === "") {
            if (live)
                faults.push(
                    `${stem}.md: missing ${key}, one of ${COST_OF_DELAY_SCALE.join(", ")} (the session proposes it, the founder corrects it)`,
                );
        } else if (!onScale(value))
            faults.push(
                `${stem}.md: ${key} ${JSON.stringify(value)} is not one of ${COST_OF_DELAY_SCALE.join(", ")}`,
            );
    }
    return faults;
}

/** The cost of delay of a record, or null when it does not carry all four numbers on the scale. */
export function costOfDelayOf(fields: Fields): CostOfDelay | null {
    if (!COST_OF_DELAY.every((key) => onScale(fields[key]))) return null;
    const n = (key: (typeof COST_OF_DELAY)[number]) =>
        Number(fields[key]) as (typeof COST_OF_DELAY_SCALE)[number];
    return {
        value: n("value"),
        "time-criticality": n("time-criticality"),
        "risk-reduction": n("risk-reduction"),
        size: n("size"),
    };
}

/**
 * The cost of delay a generator proposes for work a date brings (due:scan, work:next): the date makes
 * it time-critical, the size is that of a small job. The session reviews it and the founder corrects it.
 */
export const DATED_COST_OF_DELAY: CostOfDelay = {
    value: 3,
    "time-criticality": 8,
    "risk-reduction": 3,
    size: 2,
};

/** Weighted Shortest Job First: the cost of delay divided by the size of the job. */
export const wsjf = (c: CostOfDelay): number =>
    (c.value + c["time-criticality"] + c["risk-reduction"]) / c.size;

// ---- The index --------------------------------------------------------------------

const STATE_TITLES: Record<WorkState, string> = {
    "in-progress": "In progress",
    open: "Open",
    future: "Future",
    done: "Done",
    dropped: "Dropped",
};
export const INDEX_MARKER =
    "<!-- Generated by mise run work:index; never edit by hand. -->";

export function titleOf(stem: string, fields: Fields, body: string): string {
    const title = text(fields, "title");
    if (title !== undefined) return title;
    const heading = body.split(/\r?\n/).find((l) => l.startsWith("# "));
    return heading === undefined || heading.slice(2) === ""
        ? stem
        : heading.slice(2);
}

const escaped = (title: string): string =>
    title.replace(/([\\`*_[\]<>])/g, "\\$1");

/** The text of work/INDEX.md: records grouped by state, each state in the order of Weighted Shortest Job First (the highest first; a record without its cost of delay last), then by name. */
export function indexText(records: readonly RecordText[]): string {
    const entries: {
        stem: string;
        fields: Fields;
        title: string;
        score: number | null;
    }[] = [];
    for (const [stem, content] of records) {
        const parsed = parse(content);
        if (parsed === null) continue;
        const cost = costOfDelayOf(parsed.fields);
        entries.push({
            stem,
            fields: parsed.fields,
            title: titleOf(stem, parsed.fields, parsed.body),
            score: cost === null ? null : wsjf(cost),
        });
    }
    const lines = [INDEX_MARKER, "", "# Work index", ""];
    for (const state of STATES) {
        const inState = entries.filter((e) => e.fields["state"] === state);
        if (inState.length === 0) continue;
        lines.push(`## ${STATE_TITLES[state]}`, "");
        const sorted = inState.toSorted(
            (a, b) =>
                (b.score ?? -1) - (a.score ?? -1) ||
                (a.stem < b.stem ? -1 : a.stem > b.stem ? 1 : 0),
        );
        for (const { stem, fields, title, score } of sorted) {
            const detail = [
                ...(score === null ? [] : [`WSJF ${score.toFixed(1)}`]),
                String(fields["type"]),
                `owner ${String(fields["owner"])}`,
            ];
            if (text(fields, "assignee"))
                detail.push(`assignee ${text(fields, "assignee")}`);
            lines.push(
                `- [${escaped(title)}](${stem}.md): ${detail.join(", ")}`,
            );
        }
        lines.push("");
    }
    return `${lines.join("\n").replace(/\n+$/, "")}\n`;
}

/** What stops the index from being generated: a record that is not well formed, and an index that is committed, because two changes that edit one generated file conflict. */
export function indexFaults(
    records: readonly RecordText[],
    tracked: boolean,
): string[] {
    const faults = recordsFaults(records);
    if (tracked)
        faults.push(
            "work/INDEX.md is committed: it is generated by mise run work:index and never committed",
        );
    return faults;
}

// ---- Git ---------------------------------------------------------------------------

interface GitResult {
    readonly status: number;
    readonly stdout: string;
    readonly stderr: string;
}

function git(root: string, ...args: string[]): GitResult {
    const result = spawnSync("git", ["-C", root, ...args], {
        encoding: "utf8",
    });
    return {
        status: result.status ?? 1,
        stdout: result.stdout,
        stderr: result.stderr,
    };
}

function gitOrThrow(root: string, ...args: string[]): string {
    return capture("git", ["-C", root, ...args]);
}

export function stemOf(record: string): string {
    return basename(record).replace(/\.md$/, "");
}

/** The one push of a claim: a new branch, never forced. */
export function pushCommand(branch: string): string[] {
    return ["push", "--set-upstream", REMOTE, `HEAD:refs/heads/${branch}`];
}

const pad = (n: number): string => String(n).padStart(2, "0");

/** The record as claimed: in progress, assigned, with the claim at the end of the Log. */
export function claimedText(
    content: string,
    assignee: string,
    now: Date,
): string {
    let out = content.replace(/^state: .*$/m, "state: in-progress");
    out = /^assignee:.*$/m.test(out)
        ? out.replace(/^assignee:.*$/m, () => `assignee: ${assignee}`)
        : out.replace(
              /^(owner: .*)$/m,
              (_m, owner: string) => `${owner}\nassignee: ${assignee}`,
          );
    const stamp = `${isoDay(now)}T${pad(now.getUTCHours())}:${pad(now.getUTCMinutes())}Z`;
    return `${out.replace(/\n+$/, "")}\n- ${stamp} claimed by ${assignee}\n`;
}

/** Create and push work/<stem>. Returns the exit status and a message. */
export function claim(
    root: string,
    record: string,
    assignee: string,
    now: Date,
    worktree?: string,
): [number, string] {
    const stem = stemOf(record);
    const branch = BRANCH_PREFIX + stem;
    if (!ASSIGNEE.test(assignee))
        return [
            2,
            `--as ${quoted(assignee)} is not <agent> / <instance> (<model>)`,
        ];
    const fetched = git(root, "fetch", REMOTE, "main");
    if (fetched.status !== 0)
        return [1, `cannot read the remote: ${fetched.stderr.trim()}`];
    if (
        git(root, "ls-remote", "--exit-code", "--heads", REMOTE, branch)
            .status === 0
    )
        return [
            1,
            `${branch} exists on the remote: the record is taken, pick the next`,
        ];
    const shown = git(root, "show", `${REMOTE}/main:work/${stem}.md`);
    if (shown.status !== 0)
        return [1, `work/${stem}.md is not on ${REMOTE}/main`];
    const faults = recordFaults(stem, shown.stdout);
    const state = text(parse(shown.stdout)?.fields ?? {}, "state");
    if (faults.length > 0 || state !== "open")
        return [
            1,
            faults.length > 0
                ? faults.join("; ")
                : `the record is ${String(state)}, only an open one is claimed`,
        ];
    const path = worktree ?? join(root, ".cache", "worktrees", stem);
    const made = git(
        root,
        "worktree",
        "add",
        "-b",
        branch,
        path,
        `${REMOTE}/main`,
    );
    if (made.status !== 0)
        return [1, `cannot create the worktree: ${made.stderr.trim()}`];
    writeFileSync(
        join(path, "work", `${stem}.md`),
        claimedText(shown.stdout, assignee, now),
    );
    gitOrThrow(path, "add", `work/${stem}.md`);
    gitOrThrow(
        path,
        "commit",
        "-m",
        "chore(work): claim a record",
        "-m",
        `Authored-By: ${assignee}`,
    );
    const pushed = git(path, ...pushCommand(branch));
    if (pushed.status !== 0) {
        git(root, "worktree", "remove", "--force", path);
        git(root, "branch", "-D", branch);
        return [
            1,
            `${branch} was rejected: the record is taken, pick the next (${pushed.stderr.trim()})`,
        ];
    }
    return [0, `claimed: ${branch}, worktree ${path}`];
}

// ---- The trailer of authorship ----------------------------------------------------------

/** The faults of the authorship trailer of one commit message: exactly one of `Authored-By: <agent> / <run> (<model>)` (an agent acting alone) and `Assisted-By: <agent> (<model>)` (a developer's copilot). */
export function trailerFaults(message: string): string[] {
    const lines = message
        .split(/\r?\n/)
        .filter(
            (l) => l.startsWith("Authored-By:") || l.startsWith("Assisted-By:"),
        );
    const first = lines[0];
    if (first === undefined) return ["no Authored-By or Assisted-By trailer"];
    if (lines.length > 1)
        return ["more than one Authored-By or Assisted-By trailer"];
    if (!TRAILERS.some((form) => form.test(first)))
        return [
            `${quoted(first)} is not Authored-By: <agent> / <run> (<model>) or Assisted-By: <agent> (<model>)`,
        ];
    return [];
}

/** The abbreviated hash and the message of every non-merge commit of `base..HEAD`. */
export function commitMessages(root: string, base: string): [string, string][] {
    const listed = gitOrThrow(
        root,
        "log",
        "--no-merges",
        "--format=%h%x1f%B%x1e",
        `${base}..HEAD`,
    );
    return listed
        .split("\x1e")
        .filter((e) => e.trim() !== "")
        .map((e): [string, string] => {
            const [hash, message] = e
                .replace(/^\n+|\n+$/g, "")
                .split("\x1f", 2) as [string, string];
            return [hash, message ?? ""];
        });
}

// ---- Recurrence ---------------------------------------------------------------------

const NEXT_AUTHOR = "platform / work-next (script)";

/** The occurrences to create: for each done record with `every` and `due`, one new open record due `every` after the closed one, unless a record whose source is `next:<stem>` exists already. The date counts from the due date, never from the day of closing, so a late close does not move the series. A record that is dropped ends its recurrence. */
export function nextRecords(
    records: readonly RecordText[],
    today: Date,
): RecordText[] {
    const parsed = new Map(
        records.map(([stem, content]) => [stem, parse(content)] as const),
    );
    const taken = new Set<string>();
    for (const found of parsed.values()) {
        const source =
            found === null ? undefined : text(found.fields, "source");
        if (source !== undefined) taken.add(source);
    }
    const takenStems = new Set(parsed.keys());
    const made: RecordText[] = [];
    const todayText = isoDay(today);
    for (const [stem, found] of [...parsed].toSorted((a, b) =>
        a[0] < b[0] ? -1 : a[0] > b[0] ? 1 : 0,
    )) {
        if (found === null) continue;
        const { fields, body } = found;
        const every = text(fields, "every");
        if (fields["state"] !== "done" || every === undefined) continue;
        const due = dayOf(text(fields, "due"));
        if (due === null || parseEvery(every) === null) continue;
        const source = `next:${stem}`;
        if (taken.has(source)) continue;
        const title = titleOf(stem, fields, body);
        let name = `${todayText}-${titleSlug(title)}`;
        let suffix = 1;
        while (takenStems.has(name)) {
            suffix += 1;
            name = `${todayText}-${titleSlug(title)}-${suffix}`;
        }
        takenStems.add(name);
        taken.add(source);
        const type = text(fields, "type");
        made.push([
            name,
            recordText({
                kind:
                    type === "work-item" || type === "problem-report"
                        ? type
                        : "work-item",
                owner: text(fields, "owner") ?? "",
                author: NEXT_AUTHOR,
                created: todayText,
                title,
                description:
                    section(body, "Description") ||
                    `The next occurrence of ${stem}.`,
                due: isoDay(addEvery(due, every)),
                every,
                source,
                priority: text(fields, "priority") ?? "normal",
                costOfDelay: costOfDelayOf(fields) ?? DATED_COST_OF_DELAY,
                evidence: "The previous occurrence was closed; see its record.",
                reason: "a recurring record repeats the work of the one it follows",
                note: `opened by work:next after ${stem} was closed`,
            }),
        ]);
    }
    return made;
}

export function indexIsTracked(root: string): boolean {
    return (
        git(root, "ls-files", "--error-unmatch", "work/INDEX.md").status === 0
    );
}

export function runCheck(root: string): string[] {
    return recordsFaults(readRecords(root));
}

export function runNext(root: string, today: Date): string[] {
    for (const [stem, content] of nextRecords(readRecords(root), today)) {
        writeFileSync(join(root, "work", `${stem}.md`), content);
        console.log(`created work/${stem}.md`);
    }
    return [];
}

export function runIndex(root: string, check: boolean): string[] {
    const records = readRecords(root);
    if (check) return indexFaults(records, indexIsTracked(root));
    writeFileSync(join(root, "work", "INDEX.md"), indexText(records));
    return [];
}
