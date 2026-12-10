import { expect } from "vitest";

import { verifies } from "../../core/src/testing.ts";
import { render, weekly, type Run } from "../src/lib/dora.ts";

const SINCE = "2026-11-27";
const UNTIL = "2026-12-09";
const run = (
    workflow: string,
    conclusion: string,
    started: string,
    finished?: string,
): Run => ({ workflow, conclusion, started, finished: finished ?? started });

verifies(
    "theFourDoraMeasuresAreReadFromThePipelineRuns",
    () => {
        const runs = [
            run("apply.yml", "success", "2026-11-30T10:00:00Z"),
            run("deploy-sites.yml", "success", "2026-12-01T10:00:00Z"),
            run("apply.yml", "cancelled", "2026-12-02T10:00:00Z"),
            run("apply.yml", "success", "2026-12-08T10:00:00Z"),
        ];
        const table = weekly(runs, [], SINCE, UNTIL);
        expect(table["2026-W49"]?.deployment_frequency).toBe(2);
        expect(table["2026-W50"]?.deployment_frequency).toBe(1);
        expect(table["2026-W48"]?.deployment_frequency).toBe(0);

        const failing = weekly(
            [
                run("apply.yml", "failure", "2026-12-01T10:00:00Z"),
                run("deploy-sites.yml", "success", "2026-12-01T10:30:00Z"),
                run(
                    "apply.yml",
                    "success",
                    "2026-12-01T12:00:00Z",
                    "2026-12-01T12:10:00Z",
                ),
                run("apply.yml", "skipped", "2026-12-01T13:00:00Z"),
            ],
            [
                {
                    merged: "2026-12-01T12:00:00Z",
                    first_commit: "2026-12-01T10:00:00Z",
                },
                {
                    merged: "2026-12-02T12:00:00Z",
                    first_commit: "2026-12-02T10:00:00Z",
                },
                { merged: "2026-12-02T12:00:00Z", first_commit: null },
            ],
            SINCE,
            UNTIL,
        )["2026-W49"];
        expect(failing?.change_failure_rate).toBe(0.333);
        expect(failing?.time_to_restore_minutes).toBe(130);
        expect(failing?.open_failures).toBe(0);
        expect(failing?.change_lead_time_minutes).toBe(120);
    },
    () => {
        const open = weekly(
            [
                run("apply.yml", "failure", "2026-12-01T10:00:00Z"),
                run("deploy-sites.yml", "success", "2026-12-01T11:00:00Z"),
            ],
            [],
            SINCE,
            UNTIL,
        )["2026-W49"];
        expect(open?.time_to_restore_minutes).toBeNull();
        expect(open?.open_failures).toBe(1);

        const outside = weekly(
            [run("apply.yml", "success", "2026-11-20T10:00:00Z")],
            [],
            SINCE,
            UNTIL,
        );
        expect(
            Object.values(outside).every((w) => w.deployment_frequency === 0),
        ).toBe(true);

        const empty = weekly([], [], SINCE, UNTIL);
        expect(empty["2026-W48"]?.change_failure_rate).toBeNull();
        expect(render(empty, SINCE, UNTIL, null, null)).toContain(
            "| 2026-W48 | 0 |  |  |  | 0 |",
        );
    },
);
