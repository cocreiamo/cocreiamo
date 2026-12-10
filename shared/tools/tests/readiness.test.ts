import { mkdirSync, writeFileSync } from "node:fs";
import { join } from "node:path";

import { expect } from "vitest";

import {
    blockers,
    buildReport,
    checklistCounts,
    checklistFaults,
    deadLinks,
    grownCounts,
    oldBranches,
    readPrevious,
    renderMarkdown,
    scheduledFailures,
    scorecardGaps,
    shrinkLists,
    toJson,
    unsatisfiedRequirements,
    workRecord,
    type Framework,
    type ReportInputs,
    type ScheduledRun,
} from "../src/lib/readiness.ts";
import { pair } from "./helpers/pair.ts";
import { scratch } from "./helpers/scratch-repo.ts";

const TODAY = "2026-12-09";
const NOW = Date.UTC(2026, 11, 9, 12);
const ROOTS = ["shared", "services/sites", "architecture"];

function report(over: Partial<ReportInputs> = {}) {
    return buildReport({
        today: TODAY,
        lists: {},
        unsatisfied: {},
        schedule: { "failed-recent": 0, red: [], immediate: [] },
        branches: 0,
        links: 0,
        scorecard: { gaps: 0, score: 5 },
        checklists: { f: { total: 4, unmet: 2, excepted: 0 } },
        critical: false,
        secrets: false,
        ...over,
    });
}

const run = (
    workflowName: string,
    conclusion: string,
    createdAt: string,
): ScheduledRun => ({ workflowName, conclusion, createdAt });

pair(
    "test_readiness_lists_that_only_shrink_are_counted_per_component",
    () => {
        const files = {
            "shared/tests/pending.toml": 'pending = ["a", "b"]\n',
            "services/sites/tests/pending.toml": "pending = []\n",
            "architecture/model/unframed.toml": 'unframed = ["x"]\n',
            "tests/flaky.toml":
                '[[flaky]]\nname = "t"\n[[flaky]]\nname = "u"\n',
            "shared/other.toml": 'pending = ["ignored"]\n',
        };
        expect(shrinkLists(files, ROOTS)).toEqual({
            shared: { pending: 2 },
            "services/sites": { pending: 0 },
            architecture: { unframed: 1 },
            repository: { flaky: 2 },
        });
    },
    () => {
        const one = shrinkLists(
            { "shared/tests/pending.toml": 'pending = ["a"]\n' },
            ROOTS,
        );
        const two = shrinkLists(
            { "shared/tests/pending.toml": 'pending = ["a", "b"]\n' },
            ROOTS,
        );
        expect(one).not.toEqual(two);
        expect(one["shared"]?.["pending"]).toBe(1);
    },
);

pair(
    "test_readiness_unsatisfied_requirements_are_counted",
    () => {
        const text =
            "requirement a { }\nrequirement b { }\nsatisfy a by tools;\nrequirement def Kind { }\n";
        expect(
            unsatisfiedRequirements(
                {
                    "architecture/m.sysml": text,
                    "shared/n.sysml": "satisfy c by t;",
                },
                ROOTS,
            ),
        ).toEqual({ architecture: 1 });
    },
    () => {
        expect(
            unsatisfiedRequirements(
                {
                    "architecture/m.sysml":
                        "requirement a { }\nsatisfy a by tools;\n",
                },
                ROOTS,
            )["architecture"],
        ).toBeUndefined();
        expect(
            unsatisfiedRequirements(
                { "architecture/m.sysml": "requirement a { }\n" },
                ROOTS,
            ),
        ).toEqual({ architecture: 1 });
    },
);

pair(
    "test_readiness_failed_scheduled_runs_are_read",
    () => {
        const got = scheduledFailures(
            [
                run("Drift", "failure", "2026-12-09T04:00:00Z"),
                run("Drift", "failure", "2026-12-08T04:00:00Z"),
                run("Drift", "failure", "2026-12-05T04:00:00Z"),
                run("Drift", "success", "2026-12-04T04:00:00Z"),
                run("Fresh", "failure", "2026-12-09T04:00:00Z"),
                run("Fresh", "success", "2026-12-08T04:00:00Z"),
                run("Backup", "failure", "2026-12-09T02:00:00Z"),
            ],
            NOW,
        );
        expect(got["failed-recent"]).toBe(5);
        expect(got.red).toEqual(["Drift"]);
        expect(got.immediate).toEqual(["Backup"]);
    },
    () => {
        const got = scheduledFailures(
            [
                run("Drift", "success", "2026-12-09T04:00:00Z"),
                run("Drift", "success", "2026-12-08T04:00:00Z"),
            ],
            NOW,
        );
        expect(got["failed-recent"]).toBe(0);
        expect(got.red).toEqual([]);
        expect(got.immediate).toEqual([]);
    },
);

pair(
    "test_readiness_old_branches_are_counted",
    () => {
        expect(
            oldBranches(
                [
                    { name: "fix/a", day: "2026-12-01" },
                    { name: "main", day: "2020-01-01" },
                ],
                TODAY,
            ),
        ).toBe(1);
    },
    () => {
        expect(oldBranches([{ name: "fix/a", day: "2026-12-08" }], TODAY)).toBe(
            0,
        );
    },
);

pair(
    "test_readiness_dead_links_are_read",
    () => {
        expect(deadLinks("Total 10\nErrors 3\n")).toBe(3);
        expect(deadLinks("all good")).toBe(0);
        expect(deadLinks(null)).toBeNull();
    },
    () => {
        expect(deadLinks("Total 10\nErrors 0\n")).toBe(0);
        expect(deadLinks("Total 10\nErrors 3\n")).not.toBe(
            deadLinks("Total 10\nErrors 0\n"),
        );
    },
);

pair(
    "test_readiness_scorecard_gaps_are_counted",
    () => {
        const card = {
            score: 5.7,
            checks: [
                { name: "A", score: 10 },
                { name: "B", score: 3 },
                { name: "C", score: -1 },
                { name: "D", score: 0 },
            ],
        };
        expect(scorecardGaps(card, new Set(["D"]))).toEqual({
            gaps: 1,
            score: 5.7,
        });
        expect(scorecardGaps(null, new Set())).toBeNull();
    },
    () => {
        const card = {
            score: 9,
            checks: [
                { name: "A", score: 10 },
                { name: "B", score: 10 },
            ],
        };
        expect(scorecardGaps(card, new Set())).toEqual({ gaps: 0, score: 9 });
    },
);

pair(
    "test_readiness_unanswered_checklist_item_is_a_gap",
    () => {
        const root = scratch();
        writeFileSync(join(root, "evidence.md"), "x");
        const items = [
            { id: "1", verify: "manual", evidence: "evidence.md" },
            { id: "2", verify: "manual" },
            { id: "3", verify: "manual", evidence: "missing.md" },
            { id: "4", verify: "auto:check" },
            { id: "5", verify: "auto:nothing" },
            { id: "6", verify: "scorecard:A" },
            { id: "7", verify: "scorecard:B" },
            { id: "8", verify: "scorecard:B", exception: "a reason" },
        ];
        const card = {
            checks: [
                { name: "A", score: 10 },
                { name: "B", score: 4 },
            ],
        };
        expect(
            checklistCounts(
                { f: { name: "F", items } },
                root,
                new Set(["check"]),
                card,
            ),
        ).toEqual({ f: { total: 8, unmet: 4, excepted: 1 } });
    },
    () => {
        const root = scratch();
        writeFileSync(join(root, "evidence.md"), "x");
        const items = [
            { id: "1", verify: "manual", evidence: "evidence.md" },
            { id: "2", verify: "auto:check" },
        ];
        const counts = (list: Framework["items"]) =>
            checklistCounts(
                { f: { name: "F", items: list } },
                root,
                new Set(["check"]),
                {},
            );
        expect(counts(items)).toEqual({
            f: { total: 2, unmet: 0, excepted: 0 },
        });
        expect(
            counts([...items, { id: "3", verify: "manual" }])["f"]?.unmet,
        ).toBe(1);
    },
);

pair(
    "test_readiness_committed_checklists_are_well_formed_helper",
    () => {
        const ok: Record<string, Framework> = {
            f: {
                name: "F",
                items: [
                    { id: "1", level: "l", title: "t", verify: "auto:check" },
                ],
            },
        };
        expect(checklistFaults(ok, new Set(["check"]), () => true)).toEqual([]);
    },
    () => {
        const item = {
            id: "1",
            level: "l",
            title: "t",
            verify: "auto:nothing",
        };
        const twice = {
            f: { name: "F", items: [item, { ...item, verify: "magic" }] },
        };
        const found = checklistFaults(twice, new Set(), () => false);
        expect(found.some((f) => f.includes("repeated"))).toBe(true);
        expect(found.some((f) => f.includes("unknown way"))).toBe(true);
        expect(found.some((f) => f.includes("no task nothing"))).toBe(true);
        expect(
            checklistFaults(
                { f: { name: "F", items: [{ id: "1", verify: "manual" }] } },
                new Set(),
                () => false,
            ),
        ).not.toEqual([]);
    },
);

pair(
    "test_readiness_report_is_counts_only",
    () => {
        const markdown = renderMarkdown(report(), []);
        expect(markdown).toContain("Freeze: off");
        expect(markdown).toContain("- none");
        const blocked = renderMarkdown(report(), [
            { trigger: "t", detail: "d" },
        ]);
        expect(blocked).toContain("Freeze: ON");
        expect(blocked).toContain("- t: d");
    },
    () => {
        const markdown = renderMarkdown(report(), [
            { trigger: "t", detail: "d" },
        ]);
        expect(markdown).not.toContain("Freeze: off");
        expect(markdown).not.toContain("- none");
    },
);

pair(
    "test_readiness_one_work_record_is_updated",
    () => {
        const first = workRecord(TODAY, [], renderMarkdown(report(), []));
        expect(first).toContain("source: readiness-report");
        expect(first.split("## Log")).toHaveLength(2);
        const later = workRecord(
            "2026-12-16",
            [{ trigger: "t", detail: "d" }],
            renderMarkdown(report(), []),
            first,
        );
        expect(later).toContain('created: "2026-12-09"');
        expect(later.split("the weekly report")).toHaveLength(3);
        expect(later).toContain("priority: high");
    },
    () => {
        const first = workRecord(TODAY, [], renderMarkdown(report(), []));
        expect(first.split("the weekly report")).toHaveLength(2);
        expect(first).not.toContain("priority: high");
    },
);

pair(
    "test_readiness_counts_may_only_fall",
    () => {
        const before = report({ lists: { shared: { pending: 5 } }, links: 4 });
        const after = report({
            lists: { shared: { pending: 4 } },
            links: 4,
            checklists: { f: { total: 6, unmet: 4, excepted: 0 } },
        });
        expect(grownCounts(before, after)).toEqual([]);
        expect(blockers(after, before)).toEqual([]);
        expect(grownCounts(null, after)).toEqual([]);
        expect(JSON.parse(toJson(after))["_generated"]).toMatch(
            /^Generated by/,
        );
    },
    () => {
        const before = report({ lists: { shared: { pending: 5 } }, links: 4 });
        const found = blockers(
            report({ lists: { shared: { pending: 6 } }, links: 4 }),
            before,
        );
        expect(found.map((b) => b.trigger)).toEqual(["shrink-only-count-grew"]);
        expect(found[0]?.detail).toContain("list/shared/pending 5 to 6");
        expect(
            grownCounts(
                before,
                report({ lists: { shared: { pending: 5 } }, links: 5 }),
            ),
        ).not.toEqual([]);
        expect(
            grownCounts(
                before,
                report({
                    lists: { shared: { pending: 5 } },
                    links: 4,
                    checklists: { f: { total: 4, unmet: 3, excepted: 0 } },
                }),
            ),
        ).not.toEqual([]);
    },
);

pair(
    "test_readiness_blocker_for_each_trigger",
    () => {
        const found = blockers(
            report({
                schedule: {
                    "failed-recent": 2,
                    red: ["Drift"],
                    immediate: ["Backup"],
                },
                critical: true,
                secrets: true,
            }),
            null,
        );
        expect(new Set(found.map((b) => b.trigger))).toEqual(
            new Set([
                "scheduled-run-red-over-two-days",
                "restore-drill-failed",
                "commit-moment-over-budget",
                "secret-finding",
            ]),
        );
        expect(blockers(report(), null)).toEqual([]);
    },
    () => {
        const found = blockers(report({ critical: true }), null);
        expect(found.map((b) => b.trigger)).toEqual([
            "commit-moment-over-budget",
        ]);
        expect(blockers(report({ secrets: true }), null)).not.toEqual(found);
    },
);

pair(
    "test_readiness_committed_report_is_read_back",
    () => {
        const root = scratch();
        mkdirSync(join(root, "shared", "readiness"), { recursive: true });
        expect(readPrevious(root)).toBeNull();
        writeFileSync(
            join(root, "shared", "readiness", "latest.json"),
            toJson(report()),
        );
        expect(readPrevious(root)).toEqual(report());
    },
    () => {
        const root = scratch();
        mkdirSync(join(root, "shared", "readiness"), { recursive: true });
        writeFileSync(
            join(root, "shared", "readiness", "latest.json"),
            toJson(report({ today: "2026-12-10" })),
        );
        expect(readPrevious(root)?.date).not.toBe(TODAY);
    },
);
