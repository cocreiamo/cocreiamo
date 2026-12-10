import fc from "fast-check";
import { describe, expect, test } from "vitest";

import { failedCondition, OWNER_ID, SITE_WORKFLOW } from "../src/claims.ts";
import { dailyUptime } from "../src/history.ts";

const DAY = 86_400;
const START = 1_700_000_000;
const SITE = { repository: "example/site", status: true };
/** The claims of a job that may set the configuration of the site. */
const GOOD: Record<string, unknown> = {
    repository_owner_id: OWNER_ID,
    repository: SITE.repository,
    event_name: "push",
    ref: "refs/heads/main",
    ref_type: "branch",
    job_workflow_ref: `${SITE_WORKFLOW}refs/heads/main`,
    runner_environment: "github-hosted",
};

const stillConfigures = (claim: string, value: unknown): boolean =>
    value === GOOD[claim] ||
    (claim === "event_name" && value === "workflow_dispatch") ||
    (claim === "job_workflow_ref" && typeof value === "string" && value.startsWith(SITE_WORKFLOW));

/** Whether a verdict refuses, by name, a token that differs from the good one in any claim, to any value, or lacks it. */
const refusesAnyDifference = (verdict: (claims: Record<string, unknown>) => string | null) =>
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
            // The generated list is ours to sort in place (the lib is ES2022, which has no toSorted).
            // oxlint-disable-next-line unicorn/no-array-sort
            .sort((a, b) => a.at - b.at)
            .map((change) => ({ path: "/", up: change.up, at: change.at, status_code: null, reason: null }));
        return { events, now: (events.at(-1)?.at ?? START) + later };
    });

/** Whether an uptime has the days asked, each within what was watched, and none for a site never watched. */
const staysWithinWhatWasWatched = (uptime: typeof dailyUptime) =>
    fc.check(
        fc.property(histories, ({ events, now }) => {
            const days = uptime(events, now);
            return (
                days.length === 90 &&
                days.every(
                    (day) => (day.percent === null || (day.percent >= 0 && day.percent <= 100)) && day.down >= 0 && day.down <= DAY,
                ) &&
                days.every((day, at) => at === 0 || (days[at - 1]?.day ?? "") < day.day) &&
                (events.length > 0 || days.every((day) => day.percent === null))
            );
        }),
        { numRuns: 300 },
    );

// A verdict that never looks at the runner.
const forgetful = (claims: Record<string, unknown>) => failedCondition({ ...claims, runner_environment: "github-hosted" }, SITE);

// An uptime that counts the time down twice.
const doubled = (events: Parameters<typeof dailyUptime>[0], now: number) =>
    dailyUptime(events, now).map((day) => ({ ...day, percent: day.percent === null ? null : day.percent - (100 - day.percent) }));

describe("any claims and any history", () => {
    test("test_only_site_repository_configures_for_any_claim", () => {
        expect(failedCondition(GOOD, SITE)).toBeNull();
        const result = refusesAnyDifference((claims) => failedCondition(claims, SITE));
        expect(result.failed, fc.defaultReportMessage(result) ?? "").toBe(false);
    });

    test("test_only_site_repository_configures_for_any_claim_detects_violation", () => {
        expect(refusesAnyDifference(forgetful).failed).toBe(true);
    });

    test("test_daily_uptime_from_changes_for_any_history", () => {
        const result = staysWithinWhatWasWatched(dailyUptime);
        expect(result.failed, fc.defaultReportMessage(result) ?? "").toBe(false);
    });

    test("test_daily_uptime_from_changes_for_any_history_detects_violation", () => {
        expect(staysWithinWhatWasWatched(doubled).failed).toBe(true);
    });
});
