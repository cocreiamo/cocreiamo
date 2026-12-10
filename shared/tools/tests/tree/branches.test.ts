// The report of old work branches (src/lib/branches-check.ts).
//
// The logic is a function of its inputs, the clock included; the companion feeds it old and exempt
// branches. A scratch repository proves that the reading of the remote refs works.
import { rmSync } from "node:fs";
import { join, resolve } from "node:path";
import { afterEach, expect, test } from "vitest";

import {
    branchFaults,
    LIMITS,
    remoteBranches,
    runBranchesCheck,
    todayLocal,
} from "../../src/lib/branches-check.ts";
import { attributeOf } from "../helpers/sysml-attributes.ts";
import { git, scratch } from "../helpers/scratch-repo.ts";

const SHARED = resolve(import.meta.dirname, "..", "..", "..");
const say = () => undefined;
const TODAY = "2026-12-10";
const made: string[] = [];
afterEach(() => {
    for (const path of made.splice(0))
        rmSync(path, { recursive: true, force: true });
});

test("test_work_branches_are_short_lived", () => {
    const model = attributeOf(
        join(SHARED, "requirements", "work-branches-are-short-lived.sysml"),
        "maxDaysWorkBranch",
    );
    expect({ maxDaysWorkBranch: model.value }).toEqual(LIMITS);
    const fresh = [
        { name: "work/2026-12-09-x", day: "2026-12-08" },
        { name: "fix/a", day: "2026-12-10" },
    ];
    expect(branchFaults(fresh, TODAY)).toEqual([]);

    const directory = scratch();
    made.push(directory);
    const origin = join(directory, "origin");
    const clone = join(directory, "clone");
    git(directory, "init", "-q", "-b", "main", origin);
    git(origin, "commit", "-q", "--allow-empty", "-m", "x");
    git(origin, "branch", "fix/old");
    git(directory, "clone", "-q", origin, clone);
    expect(remoteBranches(clone).map((branch) => branch.name)).toEqual([
        "fix/old",
    ]);
    expect(runBranchesCheck(clone, todayLocal(), say)).toBe(0);
    expect(runBranchesCheck(clone, "2999-01-01", say)).toBe(1);
});

test("test_work_branches_are_short_lived_detects_violation", () => {
    const old = [
        { name: "work/2026-12-01-x", day: "2026-12-01" },
        { name: "feat/y", day: "2026-12-07" },
    ];
    const faults = branchFaults(old, TODAY);
    expect(faults).toHaveLength(2);
    expect(faults[1]).toContain("work/2026-12-01-x");
    expect(
        branchFaults([{ name: "feat/y", day: "2026-12-08" }], TODAY),
    ).toEqual([]);
    expect(
        branchFaults([{ name: "feat/y", day: "2026-12-07" }], TODAY),
        "3 days",
    ).not.toEqual([]);
    const directory = scratch();
    made.push(directory);
    const origin = join(directory, "origin");
    const clone = join(directory, "clone");
    git(directory, "init", "-q", "-b", "main", origin);
    git(origin, "commit", "-q", "--allow-empty", "-m", "x");
    for (const exempt of ["green/www", "backport/1.2", "renovate/node-26.x"])
        git(origin, "branch", exempt);
    git(directory, "clone", "-q", origin, clone);
    expect(remoteBranches(clone), "branches with a life of their own").toEqual(
        [],
    );
    expect(runBranchesCheck(clone, "2999-01-01", say)).toBe(0);
});
