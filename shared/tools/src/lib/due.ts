// Dates written in files become work records (requirements/due-dates-become-work-items.sysml).
//
// Reads what a repository has of the sources below and, for each thing due within its lead time,
// writes one new record in `work/` unless a record of the same source exists already (whatever its
// state: a closed record means that occurrence was dealt with). The source id carries the due date,
// so a date that moves in its source is a new occurrence and a date that does not move is never
// filed twice. Nothing is deleted or changed.
//
//   deadlines      `deadlines.yaml`: a list of `what`, `expires`, `renew` (and `tenant`)
//   rotations      `rotations.yaml`: a list of `what`, `rotated`, `every`, `renew`
//   dispensations  `strategy/dispensations.md`: a list item whose line holds `Ends: yyyy-mm-dd`
//   flaky          `tests/flaky.toml`: the `expires` of each entry
//   configured-by-hand  `infrastructure/configured-by-hand.yaml` (set in `due.toml`): the entries,
//                  in any section, that carry a `next_check`; due on that date, never earlier (lead 0),
//                  as "check <entry>: still by hand? exit still valid?"
//   work           a record with `due` that is overdue (a problem report), and a `future` record
//                  with `due` that is within its lead time (to take up)
//   when           a `future` record with a line `When: <stem>, ...` whose work items are all done
//
// A dated source is reminded once more, `reminder-days` (default 7) before its date, when the
// record of the first filing is still open. A register that holds no entry, or an entry without a
// valid date, fails the scan before anything is written: a register read as empty watches nothing.
import { existsSync, readFileSync, statSync } from "node:fs";
import { join } from "node:path";

import { parseTomlText, parseYamlText } from "../../../core/src/index.ts";
import {
    addEvery,
    dayOf,
    isoDay,
    parse,
    parseEvery,
    readRecords,
    recordText,
    text,
    titleOf,
    titleSlug,
    type RecordText,
} from "../../../core/src/work.ts";

export const AUTHOR = "platform / due-scan (script)";
const DEFAULT_LEAD = 30;
const DEFAULT_REMINDER = 7;
const DATED = ["deadline", "rotation", "dispensation", "flaky"];
// Not in DATED: a hand-made entry is due on its day and is not reminded before it.
export const BY_HAND = "configured-by-hand";
const FILES = {
    deadlines: "deadlines.yaml",
    rotations: "rotations.yaml",
    dispensations: "strategy/dispensations.md",
    flaky: "tests/flaky.toml",
    [BY_HAND]: "infrastructure/configured-by-hand.yaml",
} as const;
type FileSource = keyof typeof FILES;
const ENDS = /\bEnds: (\d{4}-\d{2}-\d{2})\b/;
const WHEN = /^When: (.+)$/m;
const OPEN_STATES = ["open", "in-progress"];
const DAY_MS = 86_400_000;

/** One thing that is due: where it comes from, when, and what to do. */
export interface Due {
    readonly source: string;
    readonly day: Date;
    readonly title: string;
    readonly what: string;
    readonly action: string;
    readonly link: string;
    readonly urgent: boolean;
}

function due(
    source: string,
    day: Date,
    title: string,
    what: string,
    action: string,
    link: string,
    urgent = false,
): Due {
    return { source, day, title, what, action, link, urgent };
}

const slugOf = (value: string): string => titleSlug(value, 100);
const plusDays = (day: Date, days: number): Date =>
    new Date(day.getTime() + days * DAY_MS);

// ---- Reading the sources --------------------------------------------------------

/** One entry of a register: flat keys with a string value. */
export type RegisterEntry = Readonly<Record<string, string>>;

/** The entries of a register written as a YAML list of flat mappings, or as sections that each hold such a list (the entries of every section, in order); a value that is not a string (a date the YAML reader turned into one, a number) is kept as its text. */
export function yamlList(content: string, file = "register"): RegisterEntry[] {
    const parsed = parseYamlText(file, content);
    const items: unknown[] = Array.isArray(parsed)
        ? parsed
        : parsed !== null && typeof parsed === "object"
          ? Object.values(parsed).flatMap((section) =>
                Array.isArray(section) ? (section as unknown[]) : [],
            )
          : [];
    const entries: RegisterEntry[] = [];
    for (const item of items) {
        if (item === null || typeof item !== "object" || Array.isArray(item))
            continue;
        const entry: Record<string, string> = {};
        for (const [key, value] of Object.entries(item)) {
            if (value === null || value === undefined) continue;
            entry[key] = value instanceof Date ? isoDay(value) : String(value);
        }
        entries.push(entry);
    }
    return entries;
}

export function deadlinesDue(content: string, name = "deadlines.yaml"): Due[] {
    const found: Due[] = [];
    for (const entry of yamlList(content, name)) {
        const day = dayOf(entry["expires"]);
        const what = entry["what"];
        if (day === null || !what) continue;
        const label = entry["tenant"] ? `${what} (${entry["tenant"]})` : what;
        found.push(
            due(
                `deadline:${slugOf(label)}:${isoDay(day)}`,
                day,
                `Deal with the deadline: ${label}`,
                `${label} expires on ${isoDay(day)}.`,
                entry["renew"] || "No action is written in the register.",
                name,
            ),
        );
    }
    return found;
}

export function rotationsDue(content: string, name = "rotations.yaml"): Due[] {
    const found: Due[] = [];
    for (const entry of yamlList(content, name)) {
        const rotated = dayOf(entry["rotated"]);
        const what = entry["what"];
        const every = entry["every"];
        if (
            !what ||
            rotated === null ||
            every === undefined ||
            parseEvery(every) === null
        )
            continue;
        const day = addEvery(rotated, every);
        found.push(
            due(
                `rotation:${slugOf(what)}:${isoDay(day)}`,
                day,
                `Rotate the credential: ${what}`,
                `${what} was rotated on ${isoDay(rotated)} and is to be rotated every ${every}: next on ${isoDay(day)}.`,
                entry["renew"] || "Rotate it, then record the new date.",
                name,
            ),
        );
    }
    return found;
}

export function dispensationsDue(
    content: string,
    name = "strategy/dispensations.md",
): Due[] {
    const found: Due[] = [];
    for (const line of content.split(/\r?\n/)) {
        const item = /^\s*[-*] (.*)$/.exec(line);
        const ends = ENDS.exec(line);
        const day = ends === null ? null : dayOf(ends[1]);
        if (item === null || day === null) continue;
        const itemText = item[1] ?? "";
        const cut = ENDS.exec(itemText);
        const before = cut === null ? itemText : itemText.slice(0, cut.index);
        const label = before
            .replace(/[*_`]/g, "")
            .replace(/\s+/g, " ")
            .replace(/^[ .;,-]+|[ .;,-]+$/g, "");
        if (label === "") continue;
        found.push(
            due(
                `dispensation:${slugOf(label)}:${isoDay(day)}`,
                day,
                `End or renew the dispensation: ${label}`,
                `The dispensation \`${label}\` ends on ${isoDay(day)}.`,
                "Fix what it excuses and remove it, or record a new decision that renews it with a new end date.",
                name,
            ),
        );
    }
    return found;
}

/** An entry of the register of flaky tests, as `tests/flaky.toml` writes it. */
export interface FlakyEntry {
    readonly test?: string;
    readonly evidence?: string;
    readonly "work-item"?: string;
    readonly registered?: string;
    readonly expires?: string;
}

export function flakyEntries(
    content: string,
    file = "tests/flaky.toml",
): FlakyEntry[] {
    const data = parseTomlText(file, content) as { flaky?: unknown };
    if (!Array.isArray(data.flaky)) return [];
    return (data.flaky as unknown[]).flatMap((raw): FlakyEntry[] => {
        if (raw === null || typeof raw !== "object") return [];
        const entry = raw as Record<string, unknown>;
        const pick = (key: string): string | undefined => {
            const value = entry[key];
            return typeof value === "string"
                ? value
                : value instanceof Date
                  ? isoDay(value)
                  : undefined;
        };
        const test = pick("test");
        const evidence = pick("evidence");
        const item = pick("work-item");
        const registered = pick("registered");
        const expires = pick("expires");
        return [
            {
                ...(test === undefined ? {} : { test }),
                ...(evidence === undefined ? {} : { evidence }),
                ...(item === undefined ? {} : { "work-item": item }),
                ...(registered === undefined ? {} : { registered }),
                ...(expires === undefined ? {} : { expires }),
            },
        ];
    });
}

export function flakyDue(content: string, name = "tests/flaky.toml"): Due[] {
    const found: Due[] = [];
    for (const entry of flakyEntries(content, name)) {
        const day = dayOf(entry.expires);
        const test = entry.test;
        if (day === null || !test) continue;
        found.push(
            due(
                `flaky:${slugOf(test)}:${isoDay(day)}`,
                day,
                `Fix or re-register the flaky test: ${test}`,
                `The entry of \`${test}\` in the register of flaky tests expires on ${isoDay(day)}; after that the check fails.`,
                `Fix the cause (work item \`${entry["work-item"] ?? "unknown"}\`) and remove the entry, or write a new entry with fresh evidence.`,
                name,
            ),
        );
    }
    return found;
}

/** An entry of the inventory of what is configured by hand whose `next_check` is a date: due on that day (the lead time of its source is 0), read back against the platform. */
export function byHandDue(
    content: string,
    name = "infrastructure/configured-by-hand.yaml",
): Due[] {
    const found: Due[] = [];
    for (const entry of yamlList(content, name)) {
        const day = dayOf(entry["next_check"]);
        const what = entry["what"];
        if (day === null || !what) continue;
        found.push(
            due(
                `by-hand:${slugOf(what)}:${isoDay(day)}`,
                day,
                `Check ${what}: still by hand? exit still valid?`,
                `The hand-made configuration \`${what}\` is to be read back against the platform on ${isoDay(day)} (next_check).`,
                "Read it back against the platform: is it still by hand, is its exit still valid? Then write the new next_check, or adopt it by the code, or remove the entry.",
                name,
            ),
        );
    }
    return found;
}

/** The `due` of the records themselves: an open record that is overdue, and a future record whose date is within the lead time. */
export function workDue(
    records: readonly RecordText[],
    today: Date,
    lead: number,
): Due[] {
    const found: Due[] = [];
    for (const [stem, content] of records) {
        const parsed = parse(content);
        if (parsed === null) continue;
        const day = dayOf(text(parsed.fields, "due"));
        if (day === null) continue;
        const title = titleOf(stem, parsed.fields, parsed.body);
        const state = text(parsed.fields, "state");
        const shown = isoDay(day);
        if (state !== undefined && OPEN_STATES.includes(state) && day < today) {
            found.push(
                due(
                    `overdue:${stem}:${shown}`,
                    day,
                    `Overdue: ${title}`,
                    `The record \`${stem}\` was due on ${shown} and is ${state}.`,
                    "Do it, or change its due date, or drop it.",
                    `work/${stem}.md`,
                ),
            );
        } else if (state === "future" && day <= plusDays(today, lead)) {
            found.push(
                due(
                    `due:${stem}:${shown}`,
                    day,
                    `Take up: ${title}`,
                    `The future record \`${stem}\` is due on ${shown}.`,
                    "Open the record and plan it.",
                    `work/${stem}.md`,
                ),
            );
        }
    }
    return found;
}

/** A future record with `When: <stem>, ...` whose named work items are all done. */
export function whenDue(records: readonly RecordText[], today: Date): Due[] {
    const states = new Map<string, string | undefined>();
    for (const [stem, content] of records)
        states.set(stem, text(parse(content)?.fields ?? {}, "state"));
    const found: Due[] = [];
    for (const [stem, content] of records) {
        const parsed = parse(content);
        if (parsed === null || text(parsed.fields, "state") !== "future")
            continue;
        const line = WHEN.exec(parsed.body);
        const named = (
            line === null
                ? []
                : (line[1] ?? "")
                      .split(",")
                      .map((w) => w.replace(/^[ .`]+|[ .`]+$/g, ""))
        ).filter((n) => states.has(n));
        if (named.length > 0 && named.every((n) => states.get(n) === "done")) {
            const title = titleOf(stem, parsed.fields, parsed.body);
            found.push(
                due(
                    `when:${stem}`,
                    today,
                    `Take up: ${title}`,
                    `The future record \`${stem}\` waited for ${named.join(", ")}, now done.`,
                    "Open the record and plan it.",
                    `work/${stem}.md`,
                ),
            );
        }
    }
    return found;
}

// ---- The scan ---------------------------------------------------------------------

/** `due.toml`: the lead time, the owner and, per source, a table with `file`, `lead-days` and `enabled`. */
export interface SourceTable {
    readonly file?: string;
    readonly "lead-days"?: number;
    readonly enabled?: boolean;
}
export interface DueConfig {
    readonly "lead-days"?: number;
    readonly "reminder-days"?: number;
    readonly owner?: string;
    readonly deadlines?: SourceTable;
    readonly rotations?: SourceTable;
    readonly dispensations?: SourceTable;
    readonly flaky?: SourceTable;
    readonly [BY_HAND]?: SourceTable;
    readonly work?: SourceTable;
    readonly when?: SourceTable;
}

export function loadConfig(root: string, name: string): DueConfig {
    const path = join(root, name);
    if (!existsSync(path)) return {};
    return parseTomlText(name, readFileSync(path, "utf8")) as DueConfig;
}

function settings(
    config: DueConfig,
    source: keyof Pick<DueConfig, FileSource | "work" | "when">,
) {
    const table: SourceTable = config[source] ?? {};
    return {
        enabled: table.enabled ?? true,
        file:
            table.file ??
            (source in FILES ? FILES[source as FileSource] : undefined),
        lead: Math.trunc(
            table["lead-days"] ??
                (source === BY_HAND ? 0 : config["lead-days"]) ??
                DEFAULT_LEAD,
        ),
    };
}

const isFile = (path: string): boolean =>
    existsSync(path) && statSync(path).isFile();

// The port is a list of `Due`; each source of dates has one adapter that reads its file into that
// list. `reads` names the schema field(s) the adapter takes a date from, as [schema file of
// shared/schemas/, field]; a dated field of a schema that no adapter reads is a deadline nobody
// watches (`unwatchedDeadlines`). A source with no schema (a deadline in a rotation file, the front
// matter of a work record) reads nothing here.
export interface Adapter {
    readonly read: (content: string, name: string) => Due[];
    readonly reads: readonly (readonly [string, string])[];
}
export const ADAPTERS: Readonly<Record<FileSource, Adapter>> = {
    deadlines: {
        read: deadlinesDue,
        reads: [["deadlines.schema.json", "expires"]],
    },
    rotations: { read: rotationsDue, reads: [] },
    dispensations: { read: dispensationsDue, reads: [] },
    flaky: { read: flakyDue, reads: [] },
    [BY_HAND]: {
        read: byHandDue,
        reads: [["configured-by-hand.schema.json", "next_check"]],
    },
};
export const DEADLINE_REF = "definitions.schema.json#/definitions/deadline";
const DATE_FIELDS = ["next_check", "expires", "due"];

type Json = Record<string, unknown>;
const isJson = (value: unknown): value is Json =>
    typeof value === "object" && value !== null && !Array.isArray(value);

/** The names of the properties of a schema, at any depth, that hold a deadline: those that use the shared `deadline` definition or are named like a date to watch (`renew` is the action to take, a text, not a date). */
export function datedFields(schema: unknown): Set<string> {
    const found = new Set<string>();
    const walk = (node: unknown): void => {
        if (Array.isArray(node)) node.forEach(walk);
        else if (isJson(node)) {
            const properties = node["properties"];
            if (isJson(properties))
                for (const [name, sub] of Object.entries(properties))
                    if (
                        DATE_FIELDS.includes(name) ||
                        (isJson(sub) && sub["$ref"] === DEADLINE_REF)
                    )
                        found.add(name);
            Object.values(node).forEach(walk);
        }
    };
    walk(schema);
    return found;
}

/** [schema file, field] of the deadlines of the schemas that no adapter reads. */
export function unwatchedDeadlines(
    schemas: Readonly<Record<string, unknown>>,
    adapters: Readonly<Record<string, Adapter>> = ADAPTERS,
): [string, string][] {
    const read = new Set(
        Object.values(adapters).flatMap((a) =>
            a.reads.map(([file, field]) => `${file}\u0000${field}`),
        ),
    );
    return Object.entries(schemas)
        .flatMap(([file, schema]) =>
            [...datedFields(schema)].map((field): [string, string] => [
                file,
                field,
            ]),
        )
        .filter(([file, field]) => !read.has(`${file}\u0000${field}`))
        .toSorted(
            (a, b) => a[0].localeCompare(b[0]) || a[1].localeCompare(b[1]),
        );
}

export type Collected = readonly [Due, number];

/** Everything every enabled source holds, due or not yet, with its lead days. */
export function collect(
    root: string,
    config: DueConfig,
    records: readonly RecordText[],
    today: Date,
): Collected[] {
    const out: Collected[] = [];
    for (const source of Object.keys(ADAPTERS) as FileSource[]) {
        const conf = settings(config, source);
        if (conf.file === undefined) continue;
        const path = join(root, conf.file);
        if (conf.enabled && isFile(path))
            for (const d of ADAPTERS[source].read(
                readFileSync(path, "utf8"),
                conf.file,
            ))
                out.push([d, conf.lead]);
    }
    const work = settings(config, "work");
    if (work.enabled)
        for (const d of workDue(records, today, work.lead))
            out.push([d, work.lead]);
    const when = settings(config, "when");
    if (when.enabled)
        for (const d of whenDue(records, today)) out.push([d, when.lead]);
    return out;
}

/** What makes a register unreadable: no entry at all, or an entry without what or without a real date. A file that is absent or switched off is not a fault. */
export function registerFaults(root: string, config: DueConfig): string[] {
    const checks: [FileSource, string][] = [
        ["deadlines", "expires"],
        ["rotations", "rotated"],
    ];
    const faults: string[] = [];
    for (const [source, key] of checks) {
        const conf = settings(config, source);
        if (conf.file === undefined) continue;
        const path = join(root, conf.file);
        if (!conf.enabled || !isFile(path)) continue;
        const entries = yamlList(readFileSync(path, "utf8"), conf.file);
        if (entries.length === 0)
            faults.push(
                `${conf.file}: no entry; a register read as empty watches nothing`,
            );
        entries.forEach((entry, index) => {
            const number = index + 1;
            if (!entry["what"])
                faults.push(`${conf.file}: entry ${number} has no \`what\``);
            if (dayOf(entry[key]) === null)
                faults.push(
                    `${conf.file}: entry ${number} (${entry["what"] ?? "?"}): \`${key}\` is not a date yyyy-mm-dd`,
                );
        });
    }
    const hand = settings(config, BY_HAND);
    if (hand.file !== undefined && hand.enabled) {
        const path = join(root, hand.file);
        if (
            isFile(path) &&
            byHandDue(readFileSync(path, "utf8"), hand.file).length === 0
        )
            faults.push(
                `${hand.file}: no entry with a \`next_check\` date; a register read as empty watches nothing`,
            );
    }
    return faults;
}

/** The dated things whose first record is still open and whose date is within the reminder time: the same thing, filed again under a source ending `:<n>d`. */
export function reminders(
    collected: readonly Collected[],
    takenStates: ReadonlyMap<string, string | undefined>,
    config: DueConfig,
    today: Date,
): Collected[] {
    const days = Math.trunc(config["reminder-days"] ?? DEFAULT_REMINDER);
    const out: Collected[] = [];
    for (const [d] of collected) {
        if (!DATED.includes(d.source.split(":")[0] ?? "")) continue;
        const state = takenStates.get(d.source);
        if (state === undefined || !OPEN_STATES.includes(state)) continue;
        if (!(today <= d.day && d.day <= plusDays(today, days))) continue;
        out.push([
            due(
                `${d.source}:${days}d`,
                d.day,
                `Within ${days} days: ${d.title}`,
                d.what,
                d.action,
                d.link,
                true,
            ),
            days,
        ]);
    }
    return out;
}

/** The new records to write, none for a source filed already. */
export function scan(
    root: string,
    config: DueConfig,
    today: Date,
): RecordText[] {
    const records = readRecords(root);
    const states = new Map<string, string | undefined>();
    for (const [, content] of records) {
        const parsed = parse(content);
        if (parsed !== null && "source" in parsed.fields)
            states.set(
                String(parsed.fields["source"]),
                text(parsed.fields, "state"),
            );
    }
    const taken = new Set(states.keys());
    const stems = new Set(records.map(([stem]) => stem));
    const owner = config.owner ?? "platform";
    const made: RecordText[] = [];
    const collected = collect(root, config, records, today);
    collected.push(...reminders(collected, states, config, today));
    const todayText = isoDay(today);
    const ordered = collected.toSorted(
        (a, b) =>
            a[0].day.getTime() - b[0].day.getTime() ||
            (a[0].source < b[0].source
                ? -1
                : a[0].source > b[0].source
                  ? 1
                  : 0),
    );
    for (const [d, lead] of ordered) {
        if (d.day > plusDays(today, lead) || taken.has(d.source)) continue;
        taken.add(d.source);
        const overdue = d.day < today;
        let name = `${todayText}-${titleSlug(d.title)}`;
        let suffix = 1;
        while (stems.has(name)) {
            suffix += 1;
            name = `${todayText}-${titleSlug(d.title)}-${suffix}`;
        }
        stems.add(name);
        const description = `${d.what} Source: \`${d.link}\`.\n\nWhat to do: ${d.action}`;
        made.push([
            name,
            recordText({
                kind: overdue ? "problem-report" : "work-item",
                owner,
                author: AUTHOR,
                created: todayText,
                title: d.title,
                description: `${description}\n\nAcceptance: the thing is dealt with before ${isoDay(d.day)}, and its source no longer names that date.`,
                due: isoDay(d.day),
                source: d.source,
                priority: overdue || d.urgent ? "high" : "normal",
                evidence: `${d.what} The date has passed (today is ${todayText}).`,
                reason: "the date is written in a source that no change of the repository is waiting on",
                note: `opened by due:scan from ${d.source}`,
            }),
        ]);
    }
    return made;
}
