import { resolve } from "node:path";

import { describe, expect, test } from "vitest";

import { governed, vetData } from "../../src/vet.ts";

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
