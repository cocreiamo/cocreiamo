// The budget of the critical path is the threshold of its requirement, the same number as the one of the
// commit moment, and the scheduled workflow runs the task that measures it (requirement
// criticalPathOfTheCommitMomentWithinBudget).
import { readFileSync } from "node:fs";
import { join, resolve } from "node:path";
import { expect, test } from "vitest";

import { parseTomlText } from "../../../core/src/index.ts";
import { BUDGET_SECONDS } from "../../src/lib/critical-path.ts";
import { attributeOf } from "../helpers/sysml-attributes.ts";

const SHARED = resolve(import.meta.dirname, "..", "..", "..");
const MONOREPO = resolve(SHARED, "..");

/** The scheduled workflow calls the task that measures, and the task exists. */
function weeklyRunsTheCheck(
    weekly: string,
    tasks: Record<string, unknown>,
): string[] {
    return [
        ...("ci:check-critical-path" in tasks
            ? []
            : ["no task measures the critical path"]),
        ...(weekly.includes("task: ci:check-critical-path")
            ? []
            : ["no scheduled job measures the critical path"]),
    ];
}

function tasksOf(file: string): Record<string, unknown> {
    const parsed = parseTomlText(file, readFileSync(file, "utf8"));
    const tasks = (parsed as Record<string, unknown>)["tasks"];
    if (tasks === null || typeof tasks !== "object")
        throw new Error(`${file}: no tasks`);
    return tasks as Record<string, unknown>;
}

test("test_critical_path_of_the_commit_moment_within_budget", () => {
    const { value, unit } = attributeOf(
        join(
            SHARED,
            "requirements",
            "critical-path-of-the-commit-moment-within-budget.sysml",
        ),
        "maxCriticalPathSeconds",
    );
    expect(unit, "the budget is a duration in seconds").toBe("s");
    expect(BUDGET_SECONDS, "the default of the check is the threshold").toBe(
        value,
    );
    // The budget of the commit moment is the same number as the one of its jobs.
    expect(value).toBe(
        attributeOf(
            join(SHARED, "requirements", "commit-moment-within-budget.sysml"),
            "maxCommitMomentSeconds",
        ).value,
    );
    const weekly = readFileSync(
        join(MONOREPO, ".github", "workflows", "weekly.yml"),
        "utf8",
    );
    expect(
        weeklyRunsTheCheck(weekly, tasksOf(join(MONOREPO, "mise.toml"))),
    ).toEqual([]);
});

test("test_critical_path_of_the_commit_moment_within_budget_weekly_detects_violation", () => {
    expect(weeklyRunsTheCheck("", {})).toHaveLength(2);
});
