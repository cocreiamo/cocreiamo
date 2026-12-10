import { resolve } from "node:path";

import { expect, test } from "vitest";

import {
    checkDirectory,
    GUARDS,
    type GuardName,
} from "../../src/lib/workflow-guards.ts";

const root = resolve(import.meta.dirname, "../../../..");

test("every guard finds nothing in the workflows of this repository", () => {
    for (const guard of [...Object.keys(GUARDS), "allowedActions"] as (
        GuardName | "allowedActions"
    )[])
        expect(checkDirectory(root, guard), guard).toEqual([]);
}, 60_000);
