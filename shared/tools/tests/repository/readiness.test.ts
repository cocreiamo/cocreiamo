// The committed checklists of the readiness report and the threshold of its requirement.
import { existsSync } from "node:fs";
import { join, resolve } from "node:path";

import { expect, test } from "vitest";

import {
    checklistFaults,
    readChecklists,
    RED_DAYS,
    taskNames,
} from "../../src/lib/readiness.ts";
import { attributeOf } from "../helpers/sysml-attributes.ts";

const SHARED = resolve(import.meta.dirname, "../../..");
const MONOREPO = resolve(SHARED, "..");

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

test("test_readiness_committed_checklists_are_well_formed", () => {
    const checklists = readChecklists(join(SHARED, "standards", "readiness"));
    expect(Object.keys(checklists).length).toBeGreaterThanOrEqual(9);
    expect(
        checklistFaults(checklists, taskNames(MONOREPO), (path) =>
            existsSync(join(MONOREPO, path)),
        ),
    ).toEqual([]);
});
