// `cue vet` validates the YAML, JSON and TOML files of the monorepo against the JSON Schemas of
// shared/schemas (`map.toml` says which schema governs which files), reading the schema natively with
// the `jsonschema:` qualifier: one schema, the JSON file, and no second copy to drift.
import {
    globSync,
    mkdirSync,
    mkdtempSync,
    readFileSync,
    rmSync,
    writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";

import { parse as parseJsonc } from "jsonc-parser";

import { FileError } from "./errors.ts";
import { capture } from "./exec.ts";
import { loadSchemaMap } from "./map.ts";

/** The files each schema governs, expanded from the globs of the map. */
export function governed(root: string): { schema: string; files: string[] }[] {
    const map = loadSchemaMap(join(root, "shared/schemas/map.toml"));
    return map.schema.map((entry) => ({
        schema: entry.schema,
        files: entry.files
            .flatMap((pattern) => globSync(pattern, { cwd: root }))
            .toSorted(),
    }));
}

/** CUE reads JSON, YAML and TOML; a JSONC file (comments) is read as JSON from a copy without them, in the same path under `work`. */
function readable(root: string, work: string, file: string): string {
    if (!file.endsWith(".jsonc")) return file;
    const copy = join(work, "jsonc", file.replace(/\.jsonc$/, ".json"));
    mkdirSync(dirname(copy), { recursive: true });
    writeFileSync(
        copy,
        JSON.stringify(parseJsonc(readFileSync(join(root, file), "utf8"))),
    );
    return copy;
}

/** The encoding CUE reads a file as; a JSONC file is read from its JSON copy. */
function encoding(file: string): string {
    const extension = file.slice(file.lastIndexOf(".") + 1);
    if (extension === "yml") return "yaml";
    return extension === "jsonc" ? "json" : extension;
}

/** Validates every governed file; returns one message per fault, with the file and the field CUE names. */
export function vetData(root: string): string[] {
    const work = mkdtempSync(join(tmpdir(), "vet-"));
    const faults: string[] = [];
    try {
        for (const { schema, files } of governed(root)) {
            if (files.length === 0) {
                faults.push(
                    `shared/schemas/map.toml: the schema ${schema} governs no file`,
                );
                continue;
            }
            try {
                capture(
                    "cue",
                    [
                        "vet",
                        "-c",
                        "jsonschema:",
                        join(root, "shared/schemas", schema),
                        ...files.flatMap((file) => [
                            `${encoding(file)}:`,
                            readable(root, work, file),
                        ]),
                    ],
                    { cwd: root },
                );
            } catch (error) {
                faults.push(
                    new FileError(schema, "", (error as Error).message).message,
                );
            }
        }
    } finally {
        rmSync(work, { recursive: true, force: true });
    }
    return faults;
}
