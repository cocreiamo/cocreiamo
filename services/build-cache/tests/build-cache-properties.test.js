import fc from "fast-check";
import { describe, expect, test } from "vitest";

import WRITERS from "../writers.json";
import { failedCondition } from "../src/writers.js";

const [writer] = WRITERS;
/** The claims of a job that may write. @type {Record<string, unknown>} */
const GOOD = {
    repository_id: writer.repository_id,
    repository_owner_id: writer.repository_owner_id,
    repository: writer.repository,
    event_name: "push",
    ref: "refs/heads/main",
    ref_type: "branch",
    workflow_ref: writer.workflow_refs[0],
    job_workflow_ref: writer.workflow_refs[0],
    runner_environment: "github-hosted",
};

/** @param {string} claim @param {unknown} value */
const stillWrites = (claim, value) => value === GOOD[claim] || (claim === "event_name" && value === "schedule");

/** Whether a verdict refuses, by name, a token that differs from the good one in any claim, to any value, or lacks it. @param {(claims: Record<string, unknown>) => string | null} verdict */
const refusesAnyDifference = (verdict) =>
    fc.check(
        fc.property(fc.constantFrom(...Object.keys(GOOD)), fc.anything(), fc.boolean(), (claim, value, absent) => {
            if (!absent && stillWrites(claim, value)) return true;
            const { [claim]: _dropped, ...without } = GOOD;
            const refusal = verdict(absent ? without : { ...GOOD, [claim]: value });
            return refusal !== null && Object.keys(GOOD).includes(refusal);
        }),
        { numRuns: 500 },
    );

describe("any token that was verified", () => {
    test("test_refusal_names_failed_condition_for_any_claim", () => {
        expect(failedCondition(GOOD)).toBeNull();
        const result = refusesAnyDifference((claims) => failedCondition(claims));
        expect(result.failed, fc.defaultReportMessage(result) ?? "").toBe(false);
    });

    test("test_refusal_names_failed_condition_for_any_claim_detects_violation", () => {
        // A verdict that never looks at the type of the ref.
        const forgetful = (/** @type {Record<string, unknown>} */ claims) => failedCondition({ ...claims, ref_type: "branch" });
        expect(refusesAnyDifference(forgetful).failed).toBe(true);
    });
});
