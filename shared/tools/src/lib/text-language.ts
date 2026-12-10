// No tracked text reads as Italian outside quotations of the founder's words. The quotations and the pages of
// another language are the ones the spell check declares in _typos.toml, read from there. This file holds the
// word list, which is Italian by nature, so the check skips it (SELF).
import { FileError } from "../../../core/src/errors.ts";
import { parseTomlText } from "../../../core/src/load.ts";
import type { TextFile } from "./tracked-text.ts";

/** Italian words that are no English word, frequent in running text. */
export const ITALIAN: ReadonlySet<string> = new Set([
    "della",
    "delle",
    "degli",
    "dello",
    "nella",
    "nelle",
    "nello",
    "questo",
    "questa",
    "questi",
    "anche",
    "sono",
    "perché",
    "però",
    "più",
    "cioè",
    "allora",
    "quindi",
    "essere",
    "tutto",
    "tutti",
    "ancora",
    "molto",
    "già",
    "quando",
    "senza",
    "sempre",
    "ogni",
    "dobbiamo",
    "abbiamo",
    "fare",
    "voglio",
    "puoi",
    "deve",
    "devono",
    "loro",
    "nostro",
    "nostra",
]);
export const THRESHOLD = 5;
/** The files that hold the word list and an Italian page for the companion, relative to the monorepo. */
export const SELF: readonly string[] = [
    "shared/tools/src/lib/text-language.ts",
    "shared/tools/tests/tree/text-language.test.ts",
];

export interface Declared {
    /** Paths the spell check excludes: a folder (ending in /) or a glob. */
    readonly excluded: readonly string[];
    /** Quotation patterns, in the syntax of the spell check, with any leading inline flags. */
    readonly quotations: readonly string[];
}

function strings(file: string, field: string, value: unknown): string[] {
    if (value === undefined) return [];
    if (!Array.isArray(value) || value.some((item) => typeof item !== "string"))
        throw new FileError(file, field, "is not a list of strings");
    return value as string[];
}

function table(
    file: string,
    field: string,
    value: unknown,
): Record<string, unknown> {
    if (typeof value !== "object" || value === null || Array.isArray(value))
        throw new FileError(file, field, "is not a table");
    return value as Record<string, unknown>;
}

/**
 * The exclusions, and every quotation pattern the spell check declares, its own or a file type's: the spell
 * check narrows a pattern to the files whose misspellings it may hide, while a quotation of the founder is
 * one in any file.
 */
export function declaredIn(file: string, text: string): Declared {
    const typos = table(file, "", parseTomlText(file, text));
    const quotations = strings(
        file,
        "default.extend-ignore-re",
        table(file, "default", typos["default"])["extend-ignore-re"],
    );
    const types =
        typos["type"] === undefined ? {} : table(file, "type", typos["type"]);
    for (const [name, kind] of Object.entries(types))
        quotations.push(
            ...strings(
                file,
                `type.${name}.extend-ignore-re`,
                table(file, `type.${name}`, kind)["extend-ignore-re"],
            ),
        );
    const excluded = strings(
        file,
        "files.extend-exclude",
        table(file, "files", typos["files"])["extend-exclude"],
    );
    return { excluded, quotations };
}

/** fnmatch: `*` matches any run of characters, `?` one, `[...]` a class; the whole name must match. */
export function fnmatch(name: string, pattern: string): boolean {
    let source = "";
    for (let i = 0; i < pattern.length; i++) {
        const c = pattern[i] ?? "";
        if (c === "*") source += "[\\s\\S]*";
        else if (c === "?") source += "[\\s\\S]";
        else if (c === "[") {
            const end = pattern.indexOf("]", i + 2);
            if (end < 0) source += "\\[";
            else {
                const body = pattern
                    .slice(i + 1, end)
                    .replace(/^!/, "^")
                    .replaceAll("\\", "\\\\");
                source += `[${body}]`;
                i = end;
            }
        } else source += c.replace(/[.+^${}()|\\/]/g, "\\$&");
    }
    return new RegExp(`^${source}$`).test(name);
}

export function exempt(name: string, excluded: readonly string[]): boolean {
    return excluded.some((pattern) =>
        pattern.endsWith("/")
            ? name.startsWith(pattern)
            : fnmatch(name, pattern),
    );
}

/** A pattern of the spell check as a JavaScript one: a leading `(?m)`, `(?i)` or `(?s)` becomes a flag. */
export function toRegExp(pattern: string): RegExp {
    let flags = "g";
    let rest = pattern;
    for (const match of pattern.matchAll(/^\(\?([ims]+)\)/g)) {
        flags += match[1] ?? "";
        rest = pattern.slice(match[0].length);
    }
    return new RegExp(rest, flags);
}

export function italianWords(
    text: string,
    quotations: readonly string[],
): number {
    let rest = text;
    for (const pattern of quotations)
        rest = rest.replace(toRegExp(pattern), "");
    return (rest.toLowerCase().match(/[a-zàèéìòù]+/g) ?? []).filter((word) =>
        ITALIAN.has(word),
    ).length;
}

export function textFaults(
    files: readonly TextFile[],
    declared: Declared,
): string[] {
    const faults: string[] = [];
    for (const { name, text } of files) {
        if (SELF.includes(name) || exempt(name, declared.excluded)) continue;
        const count = italianWords(text, declared.quotations);
        if (count >= THRESHOLD)
            faults.push(
                `${name}: ${String(count)} Italian words outside quotations; write it in English or quote the founder`,
            );
    }
    return faults;
}
