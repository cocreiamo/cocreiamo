import { resolve } from "node:path";

import { expect, test } from "vitest";

import { run } from "../../src/lib/flaky.ts";
import { dayOf } from "../../../core/src/work.ts";

const root = resolve(import.meta.dirname, "../../../..");

test("the register of flaky tests of the monorepo holds no expired or unowned entry", () => {
    expect(
        run(
            root,
            "tests/flaky.toml",
            dayOf(new Date().toISOString().slice(0, 10)) ?? new Date(),
        ),
    ).toBe(0);
});
