import { expect } from "vitest";

import type { RunResult, RunsACommand } from "../../core/src/process.ts";
import { verifies } from "../../core/src/testing.ts";
import {
    parseRuns,
    readRuns,
    restores,
    runsPath,
    weekly,
    weeksBetween,
} from "../src/lib/dora.ts";

const at = (text: string): number => Date.parse(text);

function line(
    conclusion: string,
    committed: string,
    started: string,
    finished: string,
): string {
    return JSON.stringify({
        conclusion,
        committed,
        run_started_at: started,
        updated_at: finished,
    });
}

/** Two workflows over two ISO weeks: 2026-W49 (Mon 2026-11-30) and 2026-W50 (Mon 2026-12-07). */
const answers: Readonly<Record<string, string>> = {
    apply: [
        line(
            "success",
            "2026-11-30T09:50:00Z",
            "2026-11-30T10:00:00Z",
            "2026-11-30T10:10:00Z",
        ),
        line(
            "failure",
            "2026-12-01T09:00:00Z",
            "2026-12-01T10:00:00Z",
            "2026-12-01T10:05:00Z",
        ),
        line(
            "cancelled",
            "2026-12-01T10:30:00Z",
            "2026-12-01T10:40:00Z",
            "2026-12-01T10:41:00Z",
        ),
        line(
            "success",
            "2026-12-01T11:00:00Z",
            "2026-12-01T11:10:00Z",
            "2026-12-01T11:30:00Z",
        ),
        line(
            "failure",
            "2026-12-08T09:00:00Z",
            "2026-12-08T10:00:00Z",
            "2026-12-08T10:05:00Z",
        ),
    ].join("\n"),
    "deploy-sites": [
        line(
            "success",
            "2026-12-02T08:00:00Z",
            "2026-12-02T08:05:00Z",
            "2026-12-02T08:15:00Z",
        ),
        line(
            "skipped",
            "2026-12-09T08:00:00Z",
            "2026-12-09T08:05:00Z",
            "2026-12-09T08:05:00Z",
        ),
    ].join("\n"),
};

function runner(
    answer: (workflow: string) => RunResult,
    asked: string[] = [],
): RunsACommand {
    return {
        run: (_program, args = []) => {
            const path = args.find((a) => a.startsWith("repos/")) ?? "";
            asked.push(path);
            const workflow = /workflows\/([^/]+)\.yml\//.exec(path)?.[1] ?? "";
            return answer(workflow);
        },
    };
}

const answering = runner((workflow) => ({
    status: 0,
    stdout: answers[workflow] ?? "",
    stderr: "",
}));

verifies(
    "theFourDoraMeasuresAreReadFromThePipelineRuns",
    () => {
        const asked: string[] = [];
        const runs = readRuns(
            runner(
                (workflow) => ({
                    status: 0,
                    stdout: answers[workflow] ?? "",
                    stderr: "",
                }),
                asked,
            ),
            "cocreiamo/cocreiamo",
            ["apply", "deploy-sites"],
            "2026-11-30",
        );
        expect(asked).toEqual([
            runsPath("cocreiamo/cocreiamo", "apply", "2026-11-30"),
            runsPath("cocreiamo/cocreiamo", "deploy-sites", "2026-11-30"),
        ]);
        expect(asked[0]).toContain("branch=main&status=completed");
        expect(runs, "a cancelled or skipped run is neither").toHaveLength(5);
        const [w49, w50, w51] = weekly(runs, "2026-11-30", "2026-12-14");
        expect(w49).toEqual({
            week: "2026-W49",
            deployments: 3,
            // 20, 20 and 40 minutes from the commit to the end of the run.
            change_lead_time_minutes: 20,
            change_failure_rate: 0.25,
            // From the failure's start, 10:00, to the end of the next apply, 11:30.
            time_to_restore_minutes: 90,
            failures_not_restored: 0,
        });
        expect(w50, "a failure not yet restored is open, never a time").toEqual(
            {
                week: "2026-W50",
                deployments: 0,
                change_lead_time_minutes: null,
                change_failure_rate: 1,
                time_to_restore_minutes: null,
                failures_not_restored: 1,
            },
        );
        expect(
            w51,
            "a week with nothing to measure is empty, never zero",
        ).toEqual({
            week: "2026-W51",
            deployments: 0,
            change_lead_time_minutes: null,
            change_failure_rate: null,
            time_to_restore_minutes: null,
            failures_not_restored: 0,
        });
        expect(
            weeksBetween("2026-12-28", "2027-01-04"),
            "a year of 53 ISO weeks",
        ).toEqual(["2026-W53", "2027-W01"]);
    },
    () => {
        expect(
            () =>
                readRuns(
                    runner(() => ({
                        status: 1,
                        stdout: "",
                        stderr: "HTTP 403",
                    })),
                    "cocreiamo/cocreiamo",
                    ["apply"],
                    "2026-11-30",
                ),
            "a failed read is a fault, never an empty history",
        ).toThrow(/apply: HTTP 403/);
        expect(() => parseRuns("apply", "not json")).toThrow(/apply, line 1/);
        expect(() =>
            parseRuns(
                "apply",
                line(
                    "success",
                    "yesterday",
                    "2026-12-01T10:00:00Z",
                    "2026-12-01T10:05:00Z",
                ),
            ),
        ).toThrow(/committed/);
        const runs = readRuns(
            answering,
            "cocreiamo/cocreiamo",
            ["apply"],
            "2026-11-30",
        );
        const unrestored = restores(
            runs.filter((r) => r.started < at("2026-12-01T11:00:00Z")),
        );
        expect(
            unrestored.map(([, minutes]) => minutes),
            "without the success after it, the failure stays open",
        ).toEqual([null]);
        const [first] = runs;
        if (first === undefined) throw new Error("no run read");
        const otherWorkflow = restores([
            ...runs.filter((r) => r.outcome === "failure").slice(0, 1),
            {
                ...first,
                workflow: "deploy-sites",
                started: at("2026-12-01T12:00:00Z"),
            },
        ]);
        expect(
            otherWorkflow.map(([, minutes]) => minutes),
            "a success of another workflow restores nothing",
        ).toEqual([null]);
    },
);
