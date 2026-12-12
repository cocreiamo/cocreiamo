import { describe, expect, test } from "vitest";

import { facts } from "../../core/src/facts.ts";
import { fitness, verifies } from "../../core/src/testing.ts";
import { recordFaults } from "../../core/src/work.ts";
import {
    alarms,
    causeOf,
    ejectionOf,
    flowLine,
    flowLines,
    measure,
    missedRunning,
    parseFlow,
    parsePulls,
    parseQueueRuns,
    percentile,
    PULL_REQUESTS_QUERY,
    type MergedPull,
    type Read,
    type RepositoryFacts,
} from "../src/lib/flow.ts";
import { preflight, render, type Gathered } from "../src/lib/founder.ts";

const HOUR = 3_600_000;
const now = Date.parse("2026-12-11T12:00:00Z");
const at = (hoursAgo: number): number => now - hoursAgo * HOUR;
const github: RepositoryFacts = facts.flow.repositories.cocreiamo;
const targets = facts.flow.targets;

const pull = (
    number: number,
    openedHoursAgo: number,
    mergedHoursAgo: number,
    extra: Partial<MergedPull> = {},
): MergedPull => ({
    number,
    created: at(openedHoursAgo),
    merged: at(mergedHoursAgo),
    bot: false,
    ejections: [],
    commits: [
        {
            oid: `c${String(number)}`,
            committed: at(openedHoursAgo),
            runs: [{ name: "required", conclusion: "SUCCESS", messages: [] }],
        },
    ],
    ...extra,
});

const healthy: Read = {
    open: [
        { number: 10, created: at(2), bot: false },
        { number: 11, created: at(30), bot: false },
        { number: 12, created: at(100), bot: true },
    ],
    merged: [pull(1, 3, 1), pull(2, 4, 2), pull(3, 2, 1), pull(4, 400, 300)],
    queue: [
        {
            branch: "gh-readonly-queue/main/pr-1-aaa",
            created: at(1.1),
            updated: at(1.05),
            conclusion: "success",
            suite: "s1",
        },
        {
            branch: "gh-readonly-queue/main/pr-1-aaa",
            created: at(1.1),
            updated: at(1.04),
            conclusion: "success",
            suite: "s2",
        },
    ],
    suites: new Map(),
};

verifies(
    "flowIsMeasuredDailyFromTheReadOfEachMonorepo",
    () => {
        const m = measure(
            healthy,
            github,
            [{ stem: "w", since: at(5) }],
            now,
            facts.flow.window_days,
        );
        expect(
            m["merged_pull_requests"],
            "a pull request merged before the window is not counted",
        ).toBe(3);
        expect(m["lead_time_median_hours"]).toBe(2);
        expect(m["lead_time_p85_hours"]).toBe(2);
        expect(
            m["wip_agent_pull_requests"],
            "a bot's pull request is not an agent's",
        ).toBe(2);
        expect(m["wip_older_than_one_day"]).toBe(1);
        expect(m["first_pass_yield"]).toBe(1);
        expect(m["queue_ejections"]).toBe(0);
        expect(m["ci_failures_real"]).toBe(0);
        expect(m["infrastructure_failure_rate"]).toBe(0);
        expect(m["queue_run_minutes"]).toBe(3.6);
        expect(m["waiting_founder_records"]).toBe(1);
        expect(m["waiting_founder_max_hours"]).toBe(5);
        const trunk = measure(
            healthy,
            facts.flow.repositories["cocreiamo-private"],
            null,
            now,
            7,
        );
        expect(
            trunk["queue_ejections"],
            "Trunk's ejections are not read: empty, never zero",
        ).toBeNull();
        expect(
            trunk["waiting_founder_records"],
            "records not read: empty, never zero",
        ).toBeNull();
        expect(flowLine("2026-12-11", "cocreiamo", m, targets)).toContain(
            "first-pass yield 100%",
        );
        expect(percentile([], 0.5)).toBeNull();
        expect(
            parsePulls({
                data: {
                    repository: { open: { nodes: [] }, merged: { nodes: [] } },
                },
            }),
        ).toEqual({ open: [], merged: [] });
        expect(
            parseQueueRuns(
                {
                    workflow_runs: [
                        {
                            event: "push",
                            head_branch: "main",
                            created_at: "x",
                            updated_at: "x",
                            conclusion: null,
                            check_suite_node_id: "s",
                        },
                    ],
                },
                github.queue,
            ),
            "a run outside the queue is not read",
        ).toEqual([]);
    },
    () => {
        const ejected = pull(5, 9, 1, {
            ejections: [
                { at: at(5), reason: "Failed: required status checks failed" },
                { at: at(4), reason: "merge conflict" },
            ],
            commits: [
                {
                    oid: "c5",
                    committed: at(9),
                    runs: [
                        {
                            name: "required",
                            conclusion: "FAILURE",
                            messages: ["API rate limit exceeded"],
                        },
                        {
                            name: "required",
                            conclusion: "FAILURE",
                            messages: ["exit code 1"],
                        },
                        {
                            name: "required",
                            conclusion: "SUCCESS",
                            messages: [],
                        },
                    ],
                },
                {
                    oid: "c6",
                    committed: at(6),
                    runs: [
                        {
                            name: "required",
                            conclusion: "FAILURE",
                            messages: ["502 Bad Gateway"],
                        },
                    ],
                },
                {
                    oid: "c7",
                    committed: at(5.5),
                    runs: [
                        {
                            name: "required",
                            conclusion: "FAILURE",
                            messages: ["assertion failed"],
                        },
                    ],
                },
            ],
        });
        const broken: Read = {
            ...healthy,
            open: Array.from({ length: 6 }, (_, i) => ({
                number: 20 + i,
                created: at(80),
                bot: false,
            })),
            merged: [ejected, pull(6, 12, 2)],
            queue: [
                {
                    branch: "gh-readonly-queue/main/pr-6-a",
                    created: at(3),
                    updated: at(2.8),
                    conclusion: "failure",
                    suite: "q1",
                },
                {
                    branch: "gh-readonly-queue/main/pr-6-b",
                    created: at(2.5),
                    updated: at(2.3),
                    conclusion: "success",
                    suite: "q2",
                },
            ],
            suites: new Map([
                [
                    "q1",
                    [
                        {
                            name: "test",
                            conclusion: "FAILURE",
                            messages: ["timeout in a test"],
                        },
                    ],
                ],
            ]),
        };
        const m = measure(broken, github, [], now, 7);
        expect(m["lead_time_median_hours"]).toBe(8);
        expect(m["wip_agent_pull_requests"]).toBe(6);
        expect(m["wip_older_than_three_days"]).toBe(6);
        expect(
            m["first_pass_yield"],
            "a failed run and an ejection both lose the first pass",
        ).toBe(0.5);
        expect(m["queue_ejections"]).toBe(2);
        expect(m["queue_ejections_conflict"]).toBe(1);
        expect(m["queue_ejections_failed_checks"]).toBe(1);
        expect(m["ci_failures_rate_limit"]).toBe(1);
        expect(m["ci_failures_github_5xx"]).toBe(1);
        expect(
            m["ci_failures_flaky"],
            "the same check passed on the same commit, and the queue passed later with no push",
        ).toBe(2);
        expect(m["ci_failures_real"]).toBe(1);
        expect(m["infrastructure_failure_rate"]).toBeGreaterThan(
            targets.infrastructure_failure_rate,
        );
        const line = flowLine("2026-12-11", "cocreiamo", m, targets);
        for (const missed of [
            "lead time median 8h (missed)",
            "WIP 6 (missed)",
            "first-pass yield 50% (missed)",
        ])
            expect(line).toContain(missed);
        expect(
            () => parsePulls({ data: {} }),
            "an answer that is not the query's fails with the field",
        ).toThrow(/data.repository/);
    },
);

describe("the causes", () => {
    test("each class is read from the messages", () => {
        expect(causeOf(["secondary rate limit"], false)).toBe("rate-limit");
        expect(causeOf(["HTTP 503 Service Unavailable"], true)).toBe(
            "github-5xx",
        );
        expect(causeOf(["expected 1"], true)).toBe("flaky");
        expect(causeOf(["expected 1"], false)).toBe("real");
        expect(ejectionOf("Removed by a maintainer: dequeued manually")).toBe(
            "manual",
        );
        expect(ejectionOf("")).toBe("other");
    });
});

const series = (days: readonly [string, string][]): string =>
    [
        "day,repository,measure,value,target,met,definition_version",
        ...days.map(
            ([day, value]) =>
                `${day},cocreiamo,first_pass_yield,${value},0.8,${Number(value) >= 0.8 ? "yes" : "no"},1`,
        ),
    ].join("\n");

fitness("aFlowTargetMissedTwoDaysRunningOpensOneWorkItem", {
    check: ({ text, open }: { text: string; open: ReadonlySet<string> }) => {
        const rows = parseFlow(text);
        return alarms(
            missedRunning(rows, "2026-12-11", facts.flow.alarm_after_days),
            rows,
            "2026-12-11",
            facts.flow.alarm_after_days,
            open,
        ).map(([stem, record]) => [stem, recordFaults(stem, record)]);
    },
    conforming: {
        text: series([
            ["2026-12-09", "0.5"],
            ["2026-12-10", "0.9"],
            ["2026-12-11", "0.5"],
        ]),
        open: new Set<string>(),
    },
    violating: {
        input: {
            text: series([
                ["2026-12-10", "0.5"],
                ["2026-12-11", "0.6"],
            ]),
            open: new Set(["flow:cocreiamo:lead_time_median_hours"]),
        },
        violations: [
            [
                "2026-12-11-flow-cocreiamo-misses-first-pass-yield-2-days-running",
                [],
            ],
        ],
    },
});

describe("the series of the flow", () => {
    test("a day already held is not written again, and the header comes first", () => {
        const first = flowLines(
            "",
            "2026-12-11",
            "cocreiamo",
            { first_pass_yield: 0.5, merged_pull_requests: 3 },
            targets,
        );
        expect(first).toEqual([
            "day,repository,measure,value,target,met,definition_version",
            "2026-12-11,cocreiamo,first_pass_yield,0.5,0.8,no,1",
            "2026-12-11,cocreiamo,merged_pull_requests,3,,,1",
        ]);
        expect(
            flowLines(
                first.join("\n"),
                "2026-12-11",
                "cocreiamo",
                { first_pass_yield: 0.9 },
                targets,
            ),
        ).toEqual([]);
        expect(
            flowLines(
                "",
                "2026-12-11",
                "cocreiamo",
                { queue_run_minutes: null },
                targets,
            )[1],
        ).toBe("2026-12-11,cocreiamo,queue_run_minutes,,5,,1");
    });
});

const record = (labels: string, links = "[]", state = "open"): string =>
    `---\ntype: work-item\nstate: ${state}\nowner: platform\nauthor: x\ncreated: "2026-12-10"\nlabels: ${labels}\nlinks: ${links}\n---\n\n# A step\n`;

const nothing: Gathered = {
    gcloud: "signed-in",
    bootstrapPlan: 0,
    approvals: [],
    records: [],
};

fitness("theFounderPreflightListsEveryStepOnlyTheFounderCanTake", {
    check: (gathered: Gathered) =>
        preflight(gathered).map((item) => `${item.kind}: ${item.command}`),
    conforming: {
        ...nothing,
        bootstrapPlan: null,
        records: [
            {
                folder: "cocreiamo",
                records: [
                    ["2026-12-10-a", record("[waiting-founder]", "[]", "done")],
                ],
            },
        ],
    },
    violating: {
        input: {
            gcloud: "expired",
            bootstrapPlan: 2,
            approvals: [
                { repository: "cocreiamo/cocreiamo", id: 7, workflow: "Apply" },
            ],
            records: [
                {
                    folder: "cocreiamo",
                    records: [
                        ["2026-12-10-a", record("[waiting-founder]")],
                        [
                            "2026-12-10-b",
                            record(
                                "[founder-browser]",
                                "[https://github.com/settings]",
                            ),
                        ],
                    ],
                },
            ],
        },
        violations: [
            "sign-in: gcloud auth login --update-adc",
            "bootstrap: mise run //infrastructure:bootstrap -- plan && mise run //infrastructure:bootstrap -- apply",
            "approval: gh run view 7 -R cocreiamo/cocreiamo --web",
            "decision: the copilot brings it in chat (cocreiamo/work/2026-12-10-a.md)",
            "browser: xdg-open https://github.com/settings",
        ],
    },
});

test("the preflight says in one line that nothing waits", () => {
    expect(render(preflight(nothing))).toBe(
        "founder preflight: nothing waits on the founder.\n",
    );
    expect(render(preflight({ ...nothing, bootstrapPlan: 1 }))).toMatch(
        /^1\. \[bootstrap\] the bootstrap plan failed/,
    );
});

test("the query of the pull requests reads the check suites of the Actions app only, and a bounded number of them", () => {
    expect(PULL_REQUESTS_QUERY).toContain(
        "checkSuites(first: 10, filterBy: {appId: 15368})",
    );
    expect(PULL_REQUESTS_QUERY).toMatch(
        /merged: pullRequests\(states: MERGED, first: (\d+)/,
    );
    const pulls = Number(
        /merged: pullRequests\(states: MERGED, first: (\d+)/.exec(
            PULL_REQUESTS_QUERY,
        )?.[1],
    );
    const commits = Number(
        /commits\(last: (\d+)\)/.exec(PULL_REQUESTS_QUERY)?.[1],
    );
    expect(pulls * commits * 10 * 20 * 3).toBeLessThanOrEqual(60_000);
});
