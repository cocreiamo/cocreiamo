import fc from "fast-check";
import { describe, expect, test } from "vitest";

import { failedCondition, OWNER_ID, SITE_WORKFLOW } from "../src/claims.js";
import { dailyUptime } from "../src/history.js";

const DAY = 86_400;
const START = 1_700_000_000;
const SITE = { repository: "example/site", status: true };
/** The claims of a job that may set the configuration of the site. @type {Record<string, unknown>} */
const GOOD = {
    repository_owner_id: OWNER_ID,
    repository: SITE.repository,
    event_name: "push",
    ref: "refs/heads/main",
    ref_type: "branch",
    job_workflow_ref: `${SITE_WORKFLOW}refs/heads/main`,
    runner_environment: "github-hosted",
};

/** @param {string} claim @param {unknown} value */
const stillConfigures = (claim, value) =>
    value === GOOD[claim] ||
    (claim === "event_name" && value === "workflow_dispatch") ||
    (claim === "job_workflow_ref" && typeof value === "string" && value.startsWith(SITE_WORKFLOW));

/** Whether a verdict refuses, by name, a token that differs from the good one in any claim, to any value, or lacks it. @param {(claims: Record<string, unknown>) => string | null} verdict */
const refusesAnyDifference = (verdict) =>
    fc.check(
        fc.property(fc.constantFrom(...Object.keys(GOOD)), fc.anything(), fc.boolean(), (claim, value, absent) => {
            if (!absent && stillConfigures(claim, value)) return true;
            const { [claim]: _dropped, ...without } = GOOD;
            const refusal = verdict(absent ? without : { ...GOOD, [claim]: value });
            return refusal !== null && Object.keys(GOOD).includes(refusal);
        }),
        { numRuns: 500 },
    );

// The changes of state of one address in time order, and a moment no earlier than the last of them.
const histories = fc
    .tuple(
        fc.array(fc.record({ at: fc.integer({ min: START, max: START + 120 * DAY }), up: fc.constantFrom(0, 1) }), { maxLength: 12 }),
        fc.integer({ min: 0, max: 30 * DAY }),
    )
    .map(([changes, later]) => {
        const events = changes
            .sort((a, b) => a.at - b.at)
            .map((change) => ({ path: "/", up: change.up, at: change.at, status_code: null, reason: null }));
        return { events, now: (events.at(-1)?.at ?? START) + later };
    });

/** Whether an uptime has the days asked, each within what was watched, and none for a site never watched. @param {typeof dailyUptime} uptime */
const staysWithinWhatWasWatched = (uptime) =>
    fc.check(
        fc.property(histories, ({ events, now }) => {
            const days = uptime(events, now);
            return (
                days.length === 90 &&
                days.every(
                    (day) => (day.percent === null || (day.percent >= 0 && day.percent <= 100)) && day.down >= 0 && day.down <= DAY,
                ) &&
                days.every((day, at) => at === 0 || days[at - 1].day < day.day) &&
                (events.length > 0 || days.every((day) => day.percent === null))
            );
        }),
        { numRuns: 300 },
    );

describe("any claims and any history", () => {
    test("test_only_site_repository_configures_for_any_claim", () => {
        expect(failedCondition(GOOD, SITE)).toBeNull();
        const result = refusesAnyDifference((claims) => failedCondition(claims, SITE));
        expect(result.failed, fc.defaultReportMessage(result) ?? "").toBe(false);
    });

    test("test_only_site_repository_configures_for_any_claim_detects_violation", () => {
        // A verdict that never looks at the runner.
        const forgetful = (/** @type {Record<string, unknown>} */ claims) =>
            failedCondition({ ...claims, runner_environment: "github-hosted" }, SITE);
        expect(refusesAnyDifference(forgetful).failed).toBe(true);
    });

    test("test_daily_uptime_from_changes_for_any_history", () => {
        const result = staysWithinWhatWasWatched(dailyUptime);
        expect(result.failed, fc.defaultReportMessage(result) ?? "").toBe(false);
    });

    test("test_daily_uptime_from_changes_for_any_history_detects_violation", () => {
        // An uptime that counts the time down twice.
        const doubled = (/** @type {Parameters<typeof dailyUptime>[0]} */ events, /** @type {number} */ now) =>
            dailyUptime(events, now).map((day) => ({ ...day, percent: day.percent === null ? null : day.percent - (100 - day.percent) }));
        expect(staysWithinWhatWasWatched(doubled).failed).toBe(true);
    });
});
