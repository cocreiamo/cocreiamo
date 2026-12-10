// The front matter of the files of the standards (skills, charters, roles, learnings, decisions,
// postmortems, work records) is flat on purpose: a field is a string, a list of strings or a map of
// strings, never deeper, so one small reader serves every check and a record that a full YAML reader
// would refuse (a colon inside a plain value) is still read. The reader is `parse` of generate-claude.ts
// (the one `generate_tool.parse` was); this module gives the checks the typed view of it.
import { parse } from "./generate-claude.ts";

export type FrontValue =
    | string
    | readonly string[]
    | Readonly<Record<string, string | readonly string[]>>;

/** The fields of one front matter, by name. */
export type Fields = Readonly<Record<string, FrontValue>>;

/** The fields of a document, or null when it has no front matter. */
export function frontMatter(text: string): Fields | null {
    return parse(text)?.fields ?? null;
}

/** The value of a field when it is a string, else undefined (a missing field and a list are both "no string"). */
export function textOf(
    fields: Fields | null | undefined,
    name: string,
): string | undefined {
    const value = fields?.[name];
    return typeof value === "string" ? value : undefined;
}

/** Python's truthiness of `fields.get(name)`: present and not empty. */
export function has(fields: Fields | null | undefined, name: string): boolean {
    const value = fields?.[name];
    if (value === undefined) return false;
    if (typeof value === "string") return value !== "";
    if (Array.isArray(value)) return value.length > 0;
    return Object.keys(value).length > 0;
}

/** The list of strings of a field, or undefined when it is not a list. */
export function listOf(
    fields: Fields | null | undefined,
    name: string,
): readonly string[] | undefined {
    const value = fields?.[name];
    return Array.isArray(value) ? (value as readonly string[]) : undefined;
}

/** The map of strings of a field, or undefined when it is not a map. */
export function mapOf(
    fields: Fields | null | undefined,
    name: string,
): Readonly<Record<string, string | readonly string[]>> | undefined {
    const value = fields?.[name];
    if (
        value === undefined ||
        typeof value === "string" ||
        Array.isArray(value)
    )
        return undefined;
    return value as Readonly<Record<string, string | readonly string[]>>;
}
