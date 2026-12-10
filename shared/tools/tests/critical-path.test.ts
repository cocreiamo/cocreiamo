// What the critical path of the commit moment is made of: the median of the runs' paths against the
// budget. The runs are values; the platform is read by `readRuns`, which the weekly task calls.
import { expect, test } from "vitest";

import {
    BUDGET_SECONDS,
    criticalPathSeconds,
    median,
    pathFaults,
} from "../src/lib/critical-path.ts";
import type { WorkflowRun } from "../src/lib/critical-path.ts";

function runOf(seconds: number): WorkflowRun {
    const end = 13 + seconds;
    const minutes = 3 + Math.floor(end / 60);
    const rest = end % 60;
    return {
        startedAt: "2026-12-04T13:03:13Z",
        jobs: [
            { completedAt: "2026-12-04T13:03:40Z" },
            {
                completedAt: `2026-12-04T13:${String(minutes).padStart(2, "0")}:${String(rest).padStart(2, "0")}Z`,
            },
        ],
    };
}

test("test_critical_path_of_the_commit_moment_within_budget_path_of_a_run", () => {
    expect(criticalPathSeconds(runOf(284))).toBe(284);
    expect(
        criticalPathSeconds({
            startedAt: "2026-12-04T13:00:00Z",
            jobs: [{ completedAt: null }, {}],
        }),
    ).toBeUndefined();
    expect(median([1, 9, 5])).toBe(5);
    expect(median([1, 9])).toBe(5);
});

test("test_critical_path_of_the_commit_moment_within_budget_default_is_the_threshold", () => {
    expect(BUDGET_SECONDS).toBe(300);
});

test("test_critical_path_of_the_commit_moment_within_budget_detects_violation", () => {
    expect(pathFaults([runOf(284), runOf(295), runOf(290)], 300)).toEqual([]);
    expect(pathFaults([runOf(301), runOf(302), runOf(310)], 300)).toHaveLength(
        1,
    );
    expect(pathFaults([], 300)).toEqual(["no completed run to measure"]);
    // One slow run does not fail the median; a slow median does.
    expect(pathFaults([runOf(284), runOf(400), runOf(290)], 300)).toEqual([]);
});
