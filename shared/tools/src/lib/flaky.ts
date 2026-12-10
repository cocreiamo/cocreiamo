// The register of flaky tests (skills/triaging-a-failed-run/SKILL.md, rule 7).
//
// The register is a TOML file of the repository (default `tests/flaky.toml`), a list of `[[flaky]]`
// tables with five fields, all required:
//   test        the name of the test, as its runner reports it
//   evidence    what was seen: the runs, the counts, the dates (never a secret)
//   work-item   the stem of a record of work/ that owns the cause, open or in progress
//   registered  the day the entry was written
//   expires     the last day the entry holds, at most MAX_DAYS after `registered`
//
// A missing file is an empty register. An entry fails the check when a field is missing, a date is
// not a date, the entry is expired (today is after `expires`), it was registered in the future, it
// lives longer than MAX_DAYS, its work item does not exist or is closed, or the test is listed twice.
import { existsSync, readFileSync, statSync } from "node:fs";
import { join } from "node:path";

import { parseTomlText } from "../../../core/src/index.ts";
import {
    dayOf,
    isoDay,
    parse,
    readRecords,
    text,
} from "../../../core/src/work.ts";

export const FIELDS = [
    "test",
    "evidence",
    "work-item",
    "registered",
    "expires",
] as const;
export const MAX_DAYS = 30;
const OPEN_STATES = ["open", "in-progress"];
const DAY_MS = 86_400_000;

/** An entry as the register writes it: what the check validates, so its values are not yet typed. */
export type RawEntry = Readonly<Record<string, unknown>>;
/** The state of each work record by stem, or null when the repository keeps no work/ to look in. */
export type WorkStates = ReadonlyMap<string, string | undefined> | null;

const present = (entry: RawEntry, field: string): string | undefined => {
    const value = entry[field];
    return typeof value === "string" && value.trim() !== "" ? value : undefined;
};

/** The faults of one entry. */
export function entryFaults(
    entry: RawEntry,
    today: Date,
    states: WorkStates,
): string[] {
    const name = present(entry, "test") ?? "an entry with no test";
    const faults: string[] = [];
    for (const field of FIELDS)
        if (present(entry, field) === undefined)
            faults.push(`${name}: no ${field}`);
    for (const field of Object.keys(entry)
        .filter((k) => !(FIELDS as readonly string[]).includes(k))
        .toSorted())
        faults.push(
            `${name}: field ${field} is not one of (${FIELDS.map((f) => `'${f}'`).join(", ")})`,
        );
    const registered = dayOf(entry["registered"]);
    const expires = dayOf(entry["expires"]);
    for (const [field, value] of [
        ["registered", registered],
        ["expires", expires],
    ] as const) {
        const raw = entry[field];
        if (raw !== undefined && raw !== "" && value === null)
            faults.push(
                `${name}: ${field} '${String(raw)}' is not a date yyyy-mm-dd`,
            );
    }
    if (registered !== null && registered > today)
        faults.push(
            `${name}: registered on ${isoDay(registered)}, which is in the future`,
        );
    if (expires !== null && expires < today)
        faults.push(
            `${name}: expired on ${isoDay(expires)}; fix the cause and remove the entry, or write a new one with fresh evidence`,
        );
    if (registered !== null && expires !== null) {
        if (expires < registered)
            faults.push(`${name}: expires before it was registered`);
        else if (expires.getTime() > registered.getTime() + MAX_DAYS * DAY_MS)
            faults.push(
                `${name}: expires more than ${MAX_DAYS} days after it was registered`,
            );
    }
    const item = present(entry, "work-item");
    if (item !== undefined && states !== null) {
        const state = states.get(item);
        if (!states.has(item))
            faults.push(`${name}: work item ${item} is not a record of work/`);
        else if (state === undefined || !OPEN_STATES.includes(state))
            faults.push(
                `${name}: work item ${item} is ${String(state)}; the cause is not owned`,
            );
    }
    return faults;
}

/** The faults of the register: each entry's, and a test listed twice. */
export function registerFaults(
    entries: readonly RawEntry[],
    today: Date,
    states: WorkStates,
): string[] {
    const faults: string[] = [];
    const seen = new Set<unknown>();
    for (const entry of entries) {
        faults.push(...entryFaults(entry, today, states));
        const test = entry["test"];
        if (seen.has(test)) faults.push(`${String(test)}: listed twice`);
        seen.add(test);
    }
    return faults;
}

/** The state of each record of work/, or null when the repository has no work/. */
export function workStates(root: string): WorkStates {
    const directory = join(root, "work");
    if (!existsSync(directory) || !statSync(directory).isDirectory())
        return null;
    const states = new Map<string, string | undefined>();
    for (const [stem, content] of readRecords(root))
        states.set(stem, text(parse(content)?.fields ?? {}, "state"));
    return states;
}

/** Reads the register and checks it; returns the exit status and prints the faults. */
export function run(root: string, register: string, today: Date): number {
    const path = join(root, register);
    if (!existsSync(path) || !statSync(path).isFile()) return 0;
    let entries: RawEntry[];
    try {
        const data = parseTomlText(register, readFileSync(path, "utf8")) as {
            flaky?: unknown;
        };
        entries = Array.isArray(data.flaky) ? (data.flaky as RawEntry[]) : [];
    } catch (error) {
        console.error(`flaky:check: ${(error as Error).message}`);
        return 1;
    }
    const faults = registerFaults(entries, today, workStates(root));
    for (const line of faults) console.error(`flaky:check: ${line}`);
    return faults.length > 0 ? 1 : 0;
}
