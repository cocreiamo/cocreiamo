// Every configuration file that is not code has a schema, and matches it.
//
// The map is `shared/schemas/map.toml`: a list of `[[schema]]` tables, each with a `schema` (a file
// of `shared/schemas/`) and the `files` it governs, as paths of the repository or globs. The files
// that must be governed are discovered from the repository, never listed: the `wrangler.jsonc` of
// every Worker, the plain JSON and YAML files at the top of `infrastructure/` and the `writers.json`
// of a service. A discovered file that no entry governs is a fault; an entry whose pattern matches
// nothing is a fault. An encrypted file (`*.enc.yaml`) is never read, nor the configuration of a
// tool (a file whose name starts with a dot) nor a descriptor of the interfaces, which
// `interfaces:check` reads.
//
// The validator is `check-jsonschema`, which mise pins; a file with comments (`.jsonc`) is given to
// it as plain JSON, comments and trailing commas removed.
import { spawnSync } from "../../../core/src/process.ts";
import { existsSync, readFileSync, statSync } from "node:fs";
import { join } from "node:path";

import type { SchemaMap } from "../../../core/src/map.ts";
import { baseName, fullMatch, suffixOf } from "./tree-files.ts";

export const MAP = "shared/schemas/map.toml";
export const SCHEMAS = "shared/schemas";

type Entries = SchemaMap["schema"];

/** Whether a file of the repository is a configuration file that needs a schema. */
export function mustBeGoverned(path: string): boolean {
    const parts = path.split("/");
    const name = baseName(path);
    if (
        name.endsWith(".enc.yaml") ||
        name.startsWith(".") ||
        name === "catalog-info.yaml"
    )
        return false;
    if (name === "wrangler.jsonc") return true;
    if (parts[0] === "infrastructure" && parts.length === 2)
        return [".json", ".yaml"].includes(suffixOf(path));
    return (
        parts[0] === "services" && parts.length === 3 && name === "writers.json"
    );
}

/** The schema of each file the patterns of the entries match, and the patterns that match none. */
export function governedBy(
    files: readonly string[],
    entries: Entries,
): { mapping: Map<string, string>; unmatched: string[] } {
    const mapping = new Map<string, string>();
    const unmatched: string[] = [];
    for (const entry of entries) {
        for (const pattern of entry.files) {
            const found = files.filter((file) => fullMatch(file, pattern));
            if (found.length === 0) unmatched.push(pattern);
            for (const file of found)
                if (!mapping.has(file)) mapping.set(file, entry.schema);
        }
    }
    return { mapping, unmatched };
}

/** The faults of the map against the files of the repository. */
export function faultsOf(files: readonly string[], entries: Entries): string[] {
    const { mapping, unmatched } = governedBy(files, entries);
    return [
        ...files
            .filter(mustBeGoverned)
            .toSorted()
            .filter((file) => !mapping.has(file))
            .map(
                (file) =>
                    `${file}: a configuration file with no schema; add it to ${MAP} with a schema in ${SCHEMAS}/`,
            ),
        ...unmatched.map(
            (pattern) => `${MAP}: the pattern ${pattern} matches no file`,
        ),
    ];
}

/** The faults of the entries whose schema file does not exist. */
export function missingSchemas(root: string, entries: Entries): string[] {
    return entries
        .filter((entry) => {
            const path = join(root, SCHEMAS, entry.schema);
            return !(existsSync(path) && statSync(path).isFile());
        })
        .map((entry) => `${MAP}: the schema ${entry.schema} does not exist`);
}

/** The JSON of a document with line comments, block comments and trailing commas. */
export function stripJsonc(text: string): string {
    let out = "";
    let inString = false;
    for (let i = 0; i < text.length; i++) {
        const c = text.charAt(i);
        if (inString) {
            out += c;
            if (c === "\\") {
                out += text.charAt(i + 1);
                i++;
            } else if (c === '"') inString = false;
        } else if (c === '"') {
            inString = true;
            out += c;
        } else if (text.startsWith("//", i)) {
            const end = text.indexOf("\n", i);
            i = end < 0 ? text.length : end - 1;
        } else if (text.startsWith("/*", i)) {
            const end = text.indexOf("*/", i);
            if (end < 0) throw new Error("a comment is never closed");
            i = end + 1;
        } else out += c;
    }
    return out.replace(/,(\s*[}\]])/g, "$1");
}

/** Whether the validator is installed here. */
export function validatorAvailable(): boolean {
    return (
        spawnSync("check-jsonschema", ["--version"], { stdio: "ignore" })
            .status === 0
    );
}

/** The faults the validator reports for each file against its schema. */
export function validate(
    root: string,
    mapping: ReadonlyMap<string, string>,
): string[] {
    const faults: string[] = [];
    for (const [name, schema] of [...mapping].toSorted(([a], [b]) =>
        a < b ? -1 : a > b ? 1 : 0,
    )) {
        const path = join(root, name);
        const command = ["--schemafile", join(root, SCHEMAS, schema)];
        const result =
            suffixOf(name) === ".jsonc"
                ? spawnSync(
                      "check-jsonschema",
                      [...command, "--default-filetype", "json", "-"],
                      {
                          input: stripJsonc(readFileSync(path, "utf8")),
                          encoding: "utf8",
                      },
                  )
                : spawnSync("check-jsonschema", [...command, path], {
                      encoding: "utf8",
                  });
        if (result.error !== undefined)
            throw new Error(
                `check-jsonschema could not start: ${result.error.message}`,
            );
        if (result.status !== 0) {
            const detail = (result.stdout + result.stderr)
                .trim()
                .replaceAll("\n", " | ");
            faults.push(`${name}: does not match ${schema}: ${detail}`);
        }
    }
    return faults;
}
