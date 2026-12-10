// The committed checklists of the readiness report and the threshold of its requirement.
import { join, resolve } from "node:path";

import { expect, test } from "vitest";

import { RED_DAYS } from "../../src/lib/readiness.ts";
import { attributeOf } from "../helpers/sysml-attributes.ts";

const SHARED = resolve(import.meta.dirname, "../../..");

test("test_readiness_threshold_of_a_red_run_is_the_requirements", () => {
    const { value, unit } = attributeOf(
        join(SHARED, "requirements", "readiness-counts-may-only-fall.sysml"),
        "maxDaysScheduledRunRed",
    );
    expect(unit).toBeUndefined();
    expect(value).toBe(RED_DAYS);
});

test("test_readiness_threshold_of_a_red_run_is_the_requirements_detects_violation", () => {
    const { value } = attributeOf(
        join(SHARED, "requirements", "readiness-counts-may-only-fall.sysml"),
        "maxDaysScheduledRunRed",
    );
    expect(value).not.toBe(RED_DAYS + 1);
});
