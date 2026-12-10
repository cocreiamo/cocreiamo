// The validators of the JSON Schemas of shared/schemas. A schema is read once, from the file that
// the check of the map (`schemas:check`) already holds; its TypeScript types are generated into
// ./generated/schema-types.ts by `mise run generate`, and `SchemaTypes` names which type each
// schema describes, so a loader returns the type of the schema it was given and nothing else.
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

import { Ajv } from "ajv";

import { FileError } from "./errors.ts";
import type { SchemaName, SchemaTypes } from "./generated/schema-types.ts";

export const schemasDirectory = resolve(import.meta.dirname, "../../schemas");

const ajv = new Ajv({ allErrors: true, strict: false });

/** Checks `value`, read from `file`, against the schema `name`; fails with the file and the field of the first fault. */
export function validate<N extends SchemaName>(
    name: N,
    file: string,
    value: unknown,
): SchemaTypes[N] {
    const validator =
        ajv.getSchema(name) ??
        ajv
            .addSchema(
                JSON.parse(
                    readFileSync(
                        resolve(schemasDirectory, `${name}.schema.json`),
                        "utf8",
                    ),
                ) as object,
                name,
            )
            .getSchema(name);
    if (validator === undefined)
        throw new FileError(file, "", `no schema ${name}`);
    if (validator(value)) return value as SchemaTypes[N];
    const [first] = validator.errors ?? [];
    const field = first?.instancePath ?? "";
    throw new FileError(
        file,
        field,
        `${first?.message ?? "does not match"} (schema ${name})`,
    );
}

const checker = new Ajv({ allErrors: true, strict: false });

/** The faults of `value` against the schema in the file `schemaFile` (draft-07, the draft of shared/schemas), one line per fault; empty when it matches. */
export function faultsAgainst(schemaFile: string, value: unknown): string[] {
    const check = checker.compile(
        JSON.parse(readFileSync(schemaFile, "utf8")) as object,
    );
    checker.removeSchema();
    if (check(value)) return [];
    return (check.errors ?? []).map(
        (error) =>
            `${error.instancePath || "/"} ${error.message ?? "does not match"}`,
    );
}

/** A check of values against a schema held in code (draft-07), compiled once: the faults of a value, one per line, as `faultsAgainst` gives them. */
export function schemaChecker(schema: object): (value: unknown) => string[] {
    const check = new Ajv({ allErrors: true, strict: true }).compile(schema);
    return (value) =>
        check(value)
            ? []
            : (check.errors ?? []).map(
                  (error) =>
                      `${error.instancePath || "/"} ${error.message ?? "does not match"}`,
              );
}
