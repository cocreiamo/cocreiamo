// `configured-by-hand.yaml` and `deadlines.yaml` as typed values: the type is the one generated from
// the JSON Schema, so a field the schema does not know does not compile; the accessors answer the
// questions the checks ask.
import { loadYaml } from "../../../../shared/core/src/index.ts";
import type { SchemaTypes } from "../../../../shared/core/src/index.ts";

export type ConfiguredByHand = SchemaTypes["configured-by-hand"];
export type Deadlines = SchemaTypes["deadlines"];
export type Deadline = Deadlines[number];

export const loadConfiguredByHand = (file: string): ConfiguredByHand =>
    loadYaml(file, "configured-by-hand");

export const loadDeadlines = (file: string): Deadlines =>
    loadYaml(file, "deadlines");

/** Every thing kept by hand, with the platform it lives on. */
export function handEntries(
    held: ConfiguredByHand,
): { platform: string; what: string; why: string }[] {
    return Object.entries(held).flatMap(([platform, entries]) =>
        entries.map((entry) => ({
            platform,
            what: entry.what,
            why: entry.why,
        })),
    );
}

/** The deadlines that expire on or before `day` (yyyy-mm-dd), soonest first. */
export function dueBy(deadlines: Deadlines, day: string): Deadline[] {
    return deadlines
        .filter((deadline) => deadline.expires <= day)
        .toSorted((a, b) => a.expires.localeCompare(b.expires));
}

/** The way an entry leaves: `none` (it stays by hand, the reason is written), `when` (an event) or `work` (a work record). */
export type Exit = "none" | "when" | "work";
const EXITS: readonly Exit[] = ["none", "when", "work"];
const exitOf = (exit: string | undefined): Exit | undefined =>
    EXITS.find((kind) => (exit ?? "").startsWith(`${kind}:`));

/** The entries of the inventory of what is configured by hand, grouped by how they leave, as the lines `inventory:show` prints; the section of what was left out on purpose is not an entry. */
export function handReport(held: ConfiguredByHand): string[] {
    const entries = Object.entries(held)
        .filter(([section]) => section !== "not_adopted")
        .flatMap(([, items]) => items);
    const lines = ["## Configured by hand", ""];
    for (const kind of EXITS)
        lines.push(
            `${kind}: ${entries.filter((e) => exitOf(e.exit) === kind).length} of ${entries.length}`,
        );
    for (const [kind, title] of [
        ["none", "Stays by hand (reason in the register)"],
        ["when", "Leaves when an event happens"],
        ["work", "Leaves by a work record"],
    ] as const) {
        lines.push("", `### ${title}`, "");
        for (const e of entries)
            if (exitOf(e.exit) === kind)
                lines.push(
                    `- [${e.status}] ${e.provider}, ${e.where_set}, ${e.owner_role}: ${e.what} (${e.exit})`,
                );
    }
    lines.push("");
    return lines;
}
