// Loaders of the files the monorepo reads: JSON, YAML, TOML and Markdown records (front matter).
// Each returns a typed value or fails with a FileError that names the file and the field. A loader
// that takes a schema name returns the type that schema describes (generated, see schemas.ts).
import { readFileSync } from "node:fs";

import { parse as parseToml } from "smol-toml";
import { parse as parseYaml } from "yaml";

import { FileError } from "./errors.ts";
import type { SchemaName, SchemaTypes } from "./generated/schema-types.ts";
import { validate } from "./schemas.ts";

export type Parsed = unknown;

function read(file: string): string {
    try {
        return readFileSync(file, "utf8");
    } catch (error) {
        throw new FileError(
            file,
            "",
            `cannot be read: ${(error as Error).message}`,
        );
    }
}

function parsing<T>(file: string, parse: () => T): T {
    try {
        return parse();
    } catch (error) {
        throw new FileError(
            file,
            "",
            `is not well formed: ${(error as Error).message}`,
        );
    }
}

export function parseJsonText(file: string, text: string): Parsed {
    return parsing(file, () => JSON.parse(text) as Parsed);
}

export function parseYamlText(file: string, text: string): Parsed {
    return parsing(file, () => parseYaml(text) as Parsed);
}

export function parseTomlText(file: string, text: string): Parsed {
    return parsing(file, () => parseToml(text) as Parsed);
}

export function loadJson<N extends SchemaName>(
    file: string,
    schema: N,
): SchemaTypes[N] {
    return validate(schema, file, parseJsonText(file, read(file)));
}

export function loadYaml<N extends SchemaName>(
    file: string,
    schema: N,
): SchemaTypes[N] {
    return validate(schema, file, parseYamlText(file, read(file)));
}

export function loadToml<N extends SchemaName>(
    file: string,
    schema: N,
): SchemaTypes[N] {
    return validate(schema, file, parseTomlText(file, read(file)));
}

/** A Markdown record: its front matter as data and the text after it. */
export interface MarkdownRecord<T> {
    readonly file: string;
    readonly data: T;
    readonly body: string;
}

/** Splits `---` front matter from the body; fails with the file when there is none. */
export function splitFrontMatter(
    file: string,
    text: string,
): { front: string; body: string } {
    const match = /^---\r?\n([\s\S]*?)\r?\n---[ \t]*(?:\r?\n|$)([\s\S]*)$/.exec(
        text,
    );
    if (match === null)
        throw new FileError(
            file,
            "",
            "has no front matter between two lines of ---",
        );
    return { front: match[1] ?? "", body: match[2] ?? "" };
}

/**
 * Reads a record and checks its front matter with `check`, which returns the typed data or throws
 * a FileError (use `field` to build one). The front matter of a record is YAML.
 */
export function loadRecord<T>(
    file: string,
    check: (data: Record<string, unknown>, field: Field) => T,
): MarkdownRecord<T> {
    const { front, body } = splitFrontMatter(file, read(file));
    const data = parseYamlText(file, front);
    if (data === null || typeof data !== "object" || Array.isArray(data)) {
        throw new FileError(file, "", "front matter is not a mapping");
    }
    return {
        file,
        data: check(data as Record<string, unknown>, fieldOf(file)),
        body,
    };
}

export type Field = (name: string, message: string) => FileError;

export function fieldOf(file: string): Field {
    return (name, message) => new FileError(file, name, message);
}

/** The value of a required string field, or a failure that names the file and the field. */
export function requiredString(
    data: Record<string, unknown>,
    name: string,
    field: Field,
): string {
    const value = data[name];
    if (typeof value !== "string" || value === "")
        throw field(name, "is required and must be a non-empty string");
    return value;
}
