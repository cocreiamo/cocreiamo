// The alarms that otherwise only send an e-mail become the evidence of a work record.
import { existsSync, mkdirSync, readFileSync } from "node:fs";
import { join } from "node:path";

import { expect } from "vitest";

import {
    alarms,
    CHECKS,
    crossedThresholds,
    downChecks,
} from "../../src/pipeline/alarms.ts";
import { ALARMS, driftReport } from "../../src/pipeline/drift-report.ts";
import { fake, tree, variant } from "./support.ts";

const budget = (body: object) => ({
    receivedMessages: [
        {
            message: {
                data: Buffer.from(JSON.stringify(body)).toString("base64"),
            },
        },
    ],
});

function reading(checks: object, pulled: object) {
    const output = join(tree(), "output");
    const f = fake({
        env: {
            HEALTHCHECKSIO_API_KEY: "read-only",
            GOOGLE_CLOUD_PROJECT: "a-project",
            GITHUB_OUTPUT: output,
        },
        answer: (url) => ({ body: url === CHECKS ? checks : pulled }),
    });
    const file = join(f.root, ".cache", "pipeline", "alarms.md");
    return { f, file, output, run: () => alarms(f.context, [file]) };
}

variant(
    "test_a_cost_or_status_alarm_becomes_a_work_record",
    async () => {
        const { f, file, output, run } = reading(
            {
                checks: [
                    { name: "drift", status: "up" },
                    { name: "status", status: "down" },
                ],
            },
            budget({
                budgetDisplayName: "Whole account, monthly",
                alertThresholdExceeded: 0.5,
                costAmount: 12.34,
                costIntervalStart: "2026-12-01T00:00:00Z",
            }),
        );
        expect(await run()).toBe(0);
        const evidence = readFileSync(file, "utf8");
        expect(evidence).toBe(
            [
                '- The budget "Whole account, monthly" crossed 50% of its amount (spent) in 2026-12.',
                '- The heartbeat "status" is down: what pings it has stopped.',
                "",
            ].join("\n"),
        );
        expect(evidence).not.toContain("12.34");
        expect(readFileSync(output, "utf8")).toContain("found=true");

        // The evidence becomes a problem report on a branch of its own, the way of the drift.
        const cwd = join(f.root, "tree");
        mkdirSync(cwd);
        const g = fake({
            root: cwd,
            env: { GITHUB_REPOSITORY: "x/y", GITHUB_OUTPUT: output },
            respond: (call) =>
                call.program === "git"
                    ? { status: 128 }
                    : call.line.startsWith("gh pr list")
                      ? { stdout: "[]" }
                      : undefined,
        });
        expect(
            await driftReport(g.context, [file, "https://run/1"], ALARMS),
        ).toBe(0);
        const record = readFileSync(
            join(
                cwd,
                "work",
                "2026-12-09-alarm-a-cost-or-status-alarm-is-raised.md",
            ),
            "utf8",
        );
        expect(record).toContain("type: problem-report");
        expect(record).toContain("# Alarm: a cost or status alarm is raised");
        expect(record).toContain('The heartbeat "status" is down');
        expect(readFileSync(output, "utf8")).toContain(
            "branch=alarm/2026-12-09",
        );
    },
    async () => {
        // Nothing raised: no evidence, so no record and no pull request.
        const quiet = reading(
            { checks: [{ name: "drift", status: "up" }] },
            budget({
                budgetDisplayName: "Whole account, monthly",
                costIntervalStart: "2026-12-01T00:00:00Z",
            }),
        );
        expect(await quiet.run()).toBe(0);
        expect(existsSync(quiet.file)).toBe(false);
        expect(readFileSync(quiet.output, "utf8")).toContain("found=false");
        // A service that cannot be read fails the step: silence is never read as no alarm.
        const f = fake({
            env: { HEALTHCHECKSIO_API_KEY: "k", GOOGLE_CLOUD_PROJECT: "p" },
            answer: () => ({ body: {}, status: 401 }),
        });
        expect(await alarms(f.context, [join(f.root, "a.md")])).toBe(1);
    },
);

variant(
    "test_a_cost_or_status_alarm_becomes_a_work_record_each_source",
    () => {
        expect(
            downChecks({
                checks: [
                    { name: "a", status: "down" },
                    { name: "b", status: "grace" },
                ],
            }),
        ).toEqual(['The heartbeat "a" is down: what pings it has stopped.']);
        expect(
            crossedThresholds(
                budget({
                    budgetDisplayName: "B",
                    forecastThresholdExceeded: 1,
                    costIntervalStart: "2026-11-01T00:00:00Z",
                }),
            ),
        ).toEqual([
            'The budget "B" crossed 100% of its amount (forecast) in 2026-11.',
        ]);
    },
    () => {
        expect(downChecks({})).toEqual([]);
        expect(
            downChecks({ checks: [{ name: "a", status: "paused" }] }),
        ).toEqual([]);
        expect(
            crossedThresholds({
                receivedMessages: [{ message: { data: "not json" } }],
            }),
        ).toEqual([]);
    },
);
