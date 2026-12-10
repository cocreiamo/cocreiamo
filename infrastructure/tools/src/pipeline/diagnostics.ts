// What failed in a run of the units: for each failed unit, the errors OpenTofu reported, without their detail (ADR-0008).
//
// A failed run used to say only `source-control: failed (run error)`, and the reason was in the
// encrypted log. What OpenTofu prints stays out of the public log (ADR-0008): its detail may carry a
// value. What is printed here is the part of each error diagnostic that does not: the summary line
// (`Error: ...`, cut at 200 characters), the address of the resource (`with ...`) and the place in
// the code (`on file line N`), which are already public in the code. A line that holds a value of an
// encrypted file this identity can read is not printed; its kind is said instead. The detail stays
// in the encrypted log of the artifact. It explains a failure and does not decide one.
import { existsSync, readFileSync } from "node:fs";

import type { Context } from "./context.ts";
import { findings, readPrivateValues, type Value } from "./leak-check.ts";
import { reportOf } from "./lib.ts";

export const MOST_LINES = 60;
export const LONGEST = 200;

const BOX = "│╷╵┌└|";
/** The unit is the prefix Terragrunt puts before a line of a unit, when it puts one. */
const PREFIX = /^\s*\[(?<unit>[A-Za-z0-9_./@-]+)\]\s*(?<rest>.*)$/;
const ERROR = /Error: (?<text>.*)$/;
const ADDRESS = /^\s*with (?<text>[^\s,][^,]*?),?\s*$/;
const PLACE = /^\s*on (?<text>\S+ line \d+)\b/;

export type Kind = "error" | "at" | "in";
export type Diagnostic = readonly [
    unit: string | null,
    kind: Kind,
    text: string,
];

export function failedUnits(file: string | undefined): string[] {
    if (file === undefined || !existsSync(file)) return [];
    try {
        return reportOf(file)
            .filter((entry) => entry.Result === "failed")
            .map((entry) => String(entry.Name));
    } catch {
        return [];
    }
}

function stripBox(line: string): string {
    let start = 0;
    const trimmed = line.trim();
    while (start < trimmed.length && BOX.includes(trimmed[start] ?? ""))
        start++;
    return trimmed.slice(start).trim();
}

/** The error diagnostics in `lines`: the summary, the address and the place of each; nothing else of what OpenTofu printed. */
export function diagnostics(lines: readonly string[]): Diagnostic[] {
    const found: Diagnostic[] = [];
    let unit: string | null = null;
    for (const raw of lines) {
        let line = raw;
        const prefixed = PREFIX.exec(line);
        if (prefixed?.groups) {
            unit = prefixed.groups["unit"] ?? null;
            line = prefixed.groups["rest"] ?? "";
        }
        line = stripBox(line);
        const patterns: [Kind, RegExpExecArray | null][] = [
            ["error", ERROR.exec(line)],
            ["at", ADDRESS.exec(line)],
            ["in", PLACE.exec(line)],
        ];
        for (const [kind, matched] of patterns) {
            if (matched?.groups) {
                found.push([
                    unit,
                    kind,
                    (matched.groups["text"] ?? "").slice(0, LONGEST),
                ]);
                break;
            }
        }
    }
    return found;
}

/** A line that cannot give a command to the runner, and fits on one line. */
export function safe(text: string): string {
    return text
        .replaceAll("::", ": :")
        .replaceAll("\r", " ")
        .replaceAll("\n", " ");
}

export type Findings = (text: string, values: readonly Value[]) => string[];

export function render(
    found: readonly Diagnostic[],
    values: readonly Value[],
    where: Findings,
    failed: readonly string[],
): string[] {
    const out: string[] = [];
    if (failed.length > 0) out.push(`failed: ${failed.join(", ")}`);
    let current: string | null | symbol = Symbol("none");
    for (const [owner, kind, text] of found.slice(0, MOST_LINES)) {
        if (owner !== current) {
            current = owner;
            out.push(`${owner ?? "a unit"}:`);
        }
        const kept = where(text, values);
        if (kept.length > 0)
            out.push(
                `  ${kind}: (not printed: it holds a value kept at ${kept.join(", ")})`,
            );
        else out.push(`  ${kind}: ${safe(text)}`);
    }
    if (found.length > MOST_LINES)
        out.push(
            `  ... and ${String(found.length - MOST_LINES)} more lines in the encrypted log`,
        );
    if (failed.length > 0 && found.length === 0)
        out.push(
            "no error diagnostic in the log: the failure is before OpenTofu, or in the encrypted log",
        );
    return out;
}

/** `show-diagnostics <log of the run> [<report of the run>]`; always 0. */
export function showDiagnostics(
    context: Context,
    argv: readonly string[],
    readValues: (context: Context) => Value[] = readPrivateValues,
): number {
    const [log, report] = argv;
    if (log === undefined) {
        context.err("usage: diagnostics <log> [<report>]");
        return 0;
    }
    const failed = failedUnits(report);
    let lines: string[] = [];
    try {
        lines = readFileSync(log, "utf8").split(/\r?\n/);
    } catch {
        lines = [];
    }
    const found = diagnostics(lines);
    if (found.length === 0 && failed.length === 0) return 0;
    let values: Value[];
    try {
        values = readValues(context);
    } catch {
        // fail closed: without the list nothing of the diagnostics is printed
        context.out(
            "diagnostics: the values that must stay private could not be read: nothing is printed",
        );
        return 0;
    }
    context.out("### Diagnostics");
    context.out(render(found, values, findings, failed).join("\n"));
    return 0;
}
