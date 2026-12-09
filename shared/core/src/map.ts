// The map of the schemas (shared/schemas/map.toml), read into a typed value or a failure that names the field.
import { readFileSync } from "node:fs";

import { FileError } from "./errors.ts";
import { parseTomlText } from "./load.ts";

export interface SchemaMap {
    readonly schema: readonly {
        readonly schema: string;
        readonly files: readonly string[];
    }[];
}

export function loadSchemaMap(file: string): SchemaMap {
    const data = parseTomlText(file, readFileSync(file, "utf8")) as {
        schema?: unknown;
    };
    if (!Array.isArray(data.schema))
        throw new FileError(
            file,
            "schema",
            "must be an array of tables [[schema]]",
        );
    const entries = data.schema.map((entry: unknown, index) => {
        const row = entry as { schema?: unknown; files?: unknown };
        if (typeof row.schema !== "string")
            throw new FileError(
                file,
                `schema[${String(index)}].schema`,
                "must be a string",
            );
        if (
            !Array.isArray(row.files) ||
            row.files.some((f) => typeof f !== "string")
        ) {
            throw new FileError(
                file,
                `schema[${String(index)}].files`,
                "must be a list of strings",
            );
        }
        return { schema: row.schema, files: row.files as string[] };
    });
    return { schema: entries };
}
