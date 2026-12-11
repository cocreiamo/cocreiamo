import { describe, expect, test } from "vitest";

import { recordFaults } from "../../../shared/core/src/work.ts";
import {
    failedOf,
    report,
    slugOf,
    type Failure,
    type Job,
    type Source,
} from "../src/scheduled-failure.ts";

const RUN = "https://github.example/o/r/actions/runs/7";
const failure: Failure = {
    workflow: "Nightly check",
    run: RUN,
    now: new Date("2026-12-10T05:07:00Z"),
};
const jobs: Job[] = [
    {
        name: "Plan of every unit",
        conclusion: "failure",
        steps: [
            { name: "Run the plan", conclusion: "failure" },
            { name: "Set up", conclusion: "success" },
        ],
    },
    { name: "Fine", conclusion: "success", steps: [] },
];
const source = (over: Partial<Source> = {}): Source => ({
    jobs: () => jobs,
    openHeads: () => [],
    onBranch: () => null,
    records: () => [],
    ...over,
});
const stemOf = (path: string): string =>
    path.replace(/^work\//, "").replace(/\.md$/, "");

describe("the record of a failed scheduled run", () => {
    test("is opened, or updated on the open branch, or added to the record open on main", () => {
        const opened = report(source(), failure);
        expect(recordFaults(stemOf(opened.record), opened.text)).toEqual([]);
        expect(opened.branch).toBe("failed-run/nightly-check-2026-12-10");
        expect(opened.text).toContain("Plan of every unit (Run the plan)");
        expect(opened.text).toContain(RUN);
        expect(opened.text).toContain('source: "scheduled-run:nightly-check"');

        const updated = report(
            source({
                openHeads: () => ["failed-run/nightly-check-2026-01-02"],
                onBranch: () => opened.text,
            }),
            failure,
        );
        expect(updated.branch).toBe("failed-run/nightly-check-2026-01-02");
        expect(updated.record).toBe(
            "work/2026-01-02-scheduled-run-nightly-check-failed.md",
        );
        expect(updated.text.split(RUN).length).toBe(
            opened.text.split(RUN).length + 1,
        );

        const kept = report(
            source({ records: () => [["2025-05-05-old", opened.text]] }),
            failure,
        );
        expect(kept.record).toBe("work/2025-05-05-old.md");
        expect(kept.text.split(RUN).length).toBe(
            opened.text.split(RUN).length + 1,
        );
    });

    test("is not added to a closed record, a record of another workflow or another workflow's branch (the companion)", () => {
        const opened = report(source(), failure);
        const closed = opened.text.replace("state: open", "state: done");
        expect(
            report(
                source({ records: () => [["2025-05-05-old", closed]] }),
                failure,
            ).record,
        ).toMatch(/^work\/2026-12-10-/);
        const other = opened.text.replace(
            "scheduled-run:nightly-check",
            "scheduled-run:x",
        );
        expect(
            report(
                source({ records: () => [["2025-05-05-old", other]] }),
                failure,
            ).record,
        ).toMatch(/^work\/2026-12-10-/);
        const wrongBranch = report(
            source({
                openHeads: () => ["failed-run/other-2026-01-02", "feat/x"],
                onBranch: () => opened.text,
            }),
            failure,
        );
        expect(wrongBranch.branch).toBe("failed-run/nightly-check-2026-12-10");
    });
});

describe("the failure of a run", () => {
    test("names the failed jobs and steps, and says so when none is marked", () => {
        expect(failedOf(jobs)).toBe("Plan of every unit (Run the plan)");
        expect(failedOf([])).toBe("no job is marked failed");
        expect(slugOf("Audit log")).toBe("audit-log");
    });
});
