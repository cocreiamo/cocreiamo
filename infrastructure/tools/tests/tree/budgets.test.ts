// The budgets of the moments and of the hosted jobs (R39, R40): thresholds of the model, held by the
// limits the workflows declare.
import { readdirSync } from "node:fs";
import { join } from "node:path";

import { expect, test } from "vitest";

import { parseYamlText } from "../../../../shared/core/src/index.ts";
import { exportModel, thresholds } from "../../src/model.ts";
import {
    jobKey,
    jobsPerEvent,
    JOBS,
    startedByThisFolder,
    timeFaults,
    type Job,
    type Workflow,
} from "../../src/repository/budgets.ts";
import { holds, rejects, specOf } from "../support.ts";
import { MONOREPO, read } from "./support.ts";

const WORKFLOWS = join(MONOREPO, ".github", "workflows");
const workflows = (): Record<string, Workflow> =>
    Object.fromEntries(
        readdirSync(WORKFLOWS)
            .filter((f) => f.endsWith(".yml"))
            .map((f) => [
                f,
                parseYamlText(f, read(join(WORKFLOWS, f))) as Workflow,
            ]),
    );

const held = thresholds(exportModel());
const seconds = (requirement: string): Map<string, number> => {
    const declared = held.get(requirement);
    if (declared === undefined)
        throw new Error(`${requirement} holds no threshold`);
    return new Map(
        [...declared].map(([name, { value, unit }]) => {
            if (name.endsWith("Seconds") && unit !== "s")
                throw new Error(`${name} is a duration in seconds`);
            return [name, Number(value)];
        }),
    );
};

const declared = seconds("R39");
const budgets = new Map(
    JOBS.map(([workflow, job, name]) => [
        jobKey(workflow, job),
        declared.get(name) ?? Number.NaN,
    ]),
);
const found = new Map<string, Job>(
    Object.entries(workflows()).flatMap(([name, workflow]) =>
        Object.entries(workflow.jobs).map(
            ([id, job]) => [jobKey(name, id), job as Job] as const,
        ),
    ),
);

const moments = specOf({
    check: ({
        jobs,
        limits,
    }: {
        jobs: Map<string, Job>;
        limits: Map<string, number>;
    }) => timeFaults(jobs, limits),
    conforming: { jobs: found, limits: budgets },
    violating: [
        {
            input: {
                jobs: new Map([
                    [jobKey("a.yml", "job"), { "timeout-minutes": 6 }],
                ]),
                limits: new Map([[jobKey("a.yml", "job"), 300]]),
            },
            violations: ["(a.yml, job): its limit exceeds the budget of 300 s"],
        },
        {
            input: {
                jobs: new Map([[jobKey("a.yml", "job"), {}]]),
                limits: new Map([[jobKey("a.yml", "job"), 300]]),
            },
            violations: ["(a.yml, job): no time limit"],
        },
        {
            input: {
                jobs: new Map(),
                limits: new Map([[jobKey("a.yml", "job"), 300]]),
            },
            violations: ["(a.yml, job): no such job"],
        },
        {
            // A job that calls a reusable workflow gives it its limit.
            input: {
                jobs: new Map([
                    [
                        jobKey("a.yml", "job"),
                        { with: { "timeout-minutes": 6 } },
                    ],
                ]),
                limits: new Map([[jobKey("a.yml", "job"), 300]]),
            },
            violations: ["(a.yml, job): its limit exceeds the budget of 300 s"],
        },
    ],
});
test("test_moments_within_budget", () => {
    expect(new Set(declared.keys())).toEqual(
        new Set(JOBS.map(([, , name]) => name)),
    );
    holds(moments)();
});
test("test_moments_within_budget_detects_violation", () => {
    rejects(moments)();
    const called = { with: { "timeout-minutes": 5 } };
    expect(
        timeFaults(
            new Map([[jobKey("a.yml", "job"), called]]),
            new Map([[jobKey("a.yml", "job"), 300]]),
        ),
    ).toEqual([]);
});

test("a job of the folders given more than five minutes fails", () => {
    for (const job of ["folders", "whole-tree"]) {
        const id = jobKey("ci.yml", job);
        expect(budgets.get(id), job).toBe(300);
        const over = new Map(found).set(id, { with: { "timeout-minutes": 6 } });
        expect(timeFaults(over, budgets)).toEqual([
            `(ci.yml, ${job}): its limit exceeds the budget of 300 s`,
        ]);
    }
});

const limits = seconds("R40");
const perPush = limits.get("maxJobsPerPush") ?? 0;
const atOnce = limits.get("maxConcurrentHostedJobs") ?? 0;
test("test_hosted_jobs_within_budget", () => {
    const started = jobsPerEvent(startedByThisFolder(workflows()));
    for (const event of ["pull_request", "push"])
        expect(started[event] ?? 0, event).toBeLessThanOrEqual(perPush);
    // Three changes pushed at the same time do not queue.
    expect(perPush * 3).toBeLessThanOrEqual(atOnce);
});
test("test_hosted_jobs_within_budget_detects_violation", () => {
    const one: Workflow = { on: { push: null }, jobs: { a: {}, b: {} } };
    const two: Workflow = { true: "push", jobs: { c: {} } };
    expect(jobsPerEvent({ "one.yml": one, "two.yml": two })).toEqual({
        push: 3,
    });
    // The jobs the CI starts for the other folders are not this folder's.
    const ci: Workflow = {
        on: ["push"],
        jobs: { folders: {}, "www-site": {}, required: {} },
    };
    const deploy: Workflow = { on: ["push"], jobs: { deploy: {} } };
    expect(
        jobsPerEvent(
            startedByThisFolder({ "ci.yml": ci, "deploy-sites.yml": deploy }),
        ),
    ).toEqual({ push: 1 });
});
