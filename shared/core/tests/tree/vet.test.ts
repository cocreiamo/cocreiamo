import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join, resolve } from "node:path";

import { describe, expect, test } from "vitest";

import { governed, vetData, withSharedDefinitions } from "../../src/vet.ts";

const root = resolve(import.meta.dirname, "../../../..");

function scratch(files: Readonly<Record<string, string>>): string {
    const dir = mkdtempSync(join(tmpdir(), "vet-"));
    for (const [name, text] of Object.entries(files)) {
        mkdirSync(dirname(join(dir, name)), { recursive: true });
        writeFileSync(join(dir, name), text);
    }
    return dir;
}

describe("the configuration files that are not code", () => {
    test("every schema of the map governs at least one file", () => {
        for (const entry of governed(root))
            expect(entry.files.length, entry.schema).toBeGreaterThan(0);
    });

    test("match their schemas, as CUE reads them", () => {
        expect(vetData(root)).toEqual([]);
    });

    test("a file with comments, or YAML, that misses a required field is a fault", () => {
        const dir = scratch({
            "shared/schemas/map.toml":
                '[[schema]]\nschema = "a.json"\nfiles = ["services/*/wrangler.jsonc", "infrastructure/*.yaml"]\n',
            "shared/schemas/a.json": '{"type": "object", "required": ["name"]}',
            "services/x/wrangler.jsonc": '{ // a name\n "name": "x",\n}',
            "infrastructure/ok.yaml": "name: y\n",
        });
        try {
            expect(vetData(dir)).toEqual([]);
            writeFileSync(
                join(dir, "services/x/wrangler.jsonc"),
                "{ // no name\n}",
            );
            expect(vetData(dir)).not.toEqual([]);
            writeFileSync(
                join(dir, "services/x/wrangler.jsonc"),
                '{"name": "x"}',
            );
            writeFileSync(join(dir, "infrastructure/ok.yaml"), "other: y\n");
            expect(vetData(dir)).not.toEqual([]);
        } finally {
            rmSync(dir, { recursive: true, force: true });
        }
    });
});

describe("a schema that takes a definition from definitions.schema.json", () => {
    const shared = { definitions: { deadline: { type: "string" } } };
    const schema = {
        properties: {
            due: { $ref: "definitions.schema.json#/definitions/deadline" },
        },
    };

    test("is given the definition and a local reference to it", () => {
        expect(withSharedDefinitions(schema, shared)).toEqual({
            properties: { due: { $ref: "#/definitions/deadline" } },
            definitions: { deadline: { type: "string" } },
        });
    });

    test("fails naming a definition the shared file does not hold", () => {
        expect(() =>
            withSharedDefinitions(schema, { definitions: {} }),
        ).toThrow("no definition deadline");
    });
});
