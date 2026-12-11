import { resolve } from "node:path";

import { expect, test } from "vitest";

import { runCheck, runIndex } from "../../../core/src/work.ts";

const root = resolve(import.meta.dirname, "../../../..");

test("the records of work/ at the root of the monorepo are well formed and no index is committed", () => {
    expect(runCheck(root)).toEqual([]);
    expect(runIndex(root, true)).toEqual([]);
});
