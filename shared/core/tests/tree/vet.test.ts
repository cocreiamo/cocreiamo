import { resolve } from "node:path";

import { describe, expect, test } from "vitest";

import { governed, vetData, withSharedDefinitions } from "../../src/vet.ts";

const root = resolve(import.meta.dirname, "../../../..");

describe("the configuration files that are not code", () => {
    test("every schema of the map governs at least one file", () => {
        for (const entry of governed(root))
            expect(entry.files.length, entry.schema).toBeGreaterThan(0);
    });

    test("match their schemas, as CUE reads them", () => {
        expect(vetData(root)).toEqual([]);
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
