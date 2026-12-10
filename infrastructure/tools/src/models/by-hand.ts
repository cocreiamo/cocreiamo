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
