// These tests read the whole tree and run cue and prettier of the machine: `mise run typed:test`, not the sandbox.
import { resolve } from "node:path";

import { describe, expect, test } from "vitest";

import { check } from "../../src/generate.ts";
import { requirementsOf } from "../../src/requirements.ts";

const root = resolve(import.meta.dirname, "../../../..");

describe("the generated files", () => {
    test("are what their sources write", async () => {
        expect(await check(root)).toEqual([]);
    });

    test("the requirements of the models are found", () => {
        expect(requirementsOf(root).length).toBeGreaterThan(300);
    });
});
