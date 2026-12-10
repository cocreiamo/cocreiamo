import { spawnSync } from "../../core/src/process.ts";
import {
    existsSync,
    mkdirSync,
    readdirSync,
    readFileSync,
    writeFileSync,
} from "node:fs";
import { join } from "node:path";

import { beforeEach, expect } from "vitest";

import { verifies } from "../../core/src/testing.ts";
import {
    appendSeries,
    cost,
    deletions,
    lastCompleteWeek,
    leadMinutes,
    perWeek,
    rejected,
    reopenings,
    rework,
    SECURITY_MEASURES,
    securityTotals,
    SERIES_HEADER,
    SERIES_MEASURES,
    seriesFaults,
    seriesLines,
    verdicts,
    escapedDefects,
    type History,
} from "../src/lib/metrics.ts";
import { pair } from "./helpers/pair.ts";
import { git, scratchRepo, scratch } from "./helpers/scratch-repo.ts";

const BIN = join(import.meta.dirname, "../src/bin/metrics-report.ts");
const BLOCK = `\`\`\`lot-close
tokens_author: 100
seconds_author: 60
tool_uses_author: 3
tokens_judge: 50
seconds_judge: 30
tool_uses_judge: 1
tokens_fixer: 0
seconds_fixer: 0
tool_uses_fixer: 0
verification_rounds: 1
rework_rounds: 0
findings_blocking: 0
findings_question: 0
findings_note: 0
findings_confirmed: 0
\`\`\``;
const VERDICT_REJECTED =
    "- 2026-12-03T10:00Z verdict rejected by judge / run-1 (sonnet)";
const VERDICT_ACCEPTED =
    "- 2026-12-03T11:00Z verdict accepted by judge / run-2 (sonnet)";

function record(
    state: string,
    options: {
        type?: string;
        links?: string;
        log?: string;
        extra?: string;
    } = {},
): string {
    const { type = "work-item", links = "[]", log = "", extra = "" } = options;
    return `---
type: ${type}
state: ${state}
owner: platform
author: platform / instance-1 (sonnet) from .github
created: "2026-12-03"
links: ${links}
---

# A record

## Description

Text.
${extra}
## Log

- 2026-12-03T00:00Z opened
${log}
`;
}

function commit(root: string, stem: string, text: string, when: string): void {
    mkdirSync(join(root, "work"), { recursive: true });
    writeFileSync(join(root, "work", `${stem}.md`), text);
    git(root, "add", "-A");
    git(root, "commit", "-q", "-m", stem, "--date", when);
}

function repository(): string {
    const root = scratchRepo();
    const item = "2026-12-03-the-item";
    commit(root, item, record("open"), "2026-12-03T10:00:00+00:00");
    commit(
        root,
        item,
        record("done", {
            log: `${VERDICT_REJECTED}\n${VERDICT_ACCEPTED}`,
            extra: BLOCK,
        }),
        "2026-12-03T10:30:00+00:00",
    );
    commit(
        root,
        "2026-12-03-the-bug",
        record("open", {
            type: "problem-report",
            links: `[${item}.md]`,
        }).replace("## Log", "## Evidence\n\nA trace.\n\n## Log"),
        "2026-12-03T12:00:00+00:00",
    );
    return root;
}

function run(root: string, ...args: string[]) {
    return spawnSync(process.execPath, [BIN, "--root", root, ...args], {
        encoding: "utf8",
    });
}

const history = (...pairs: [string, string | null][]): History => pairs;

verifies(
    "changeLeadTimeIsFromFirstCommitToDone",
    () => {
        const base: [string, string][] = [
            ["2026-12-03T10:00:00+00:00", "open"],
            ["2026-12-03T10:20:00+00:00", "in-progress"],
            ["2026-12-03T10:30:00+00:00", "done"],
        ];
        expect(leadMinutes(base)).toBe(30);
        expect(
            leadMinutes([
                ...base,
                ["2026-12-03T11:00:00+00:00", "open"],
                ["2026-12-03T12:00:00+00:00", "done"],
            ]),
            "the last time it became done",
        ).toBe(120);
        expect(
            leadMinutes([...base, ["2026-12-03T13:00:00+00:00", "done"]]),
            "a commit that keeps done is not a new done",
        ).toBe(30);
    },
    () => {
        expect(leadMinutes([])).toBeNull();
        expect(leadMinutes([["2026-12-03T10:00:00+00:00", "open"]])).toBeNull();
        expect(
            leadMinutes([
                ["2026-12-03T10:00:00+00:00", "done"],
                ["2026-12-03T11:00:00+00:00", "open"],
            ]),
        ).toBeNull();
        expect(
            leadMinutes([
                ["x", "open"],
                ["y", "done"],
            ]),
            "not a time",
        ).toBeNull();
        expect(
            leadMinutes([
                ["2026-12-03T10:00:00+00:00", "open"],
                ["2026-12-03T09:00:00+00:00", "done"],
            ]),
        ).toBeNull();
    },
);

verifies(
    "reworkRateIsDoneItemsReopenedOrRejudged",
    () => {
        const reopened = history(
            ["t1", "open"],
            ["t2", "done"],
            ["t3", "open"],
            ["t4", "done"],
        );
        expect(reopenings(reopened)).toBe(1);
        expect(
            rework(
                reopened,
                `## Log\n${VERDICT_REJECTED}\n${VERDICT_ACCEPTED}\n`,
            ),
        ).toBe(2);
        expect(rework([["t1", "open"]], `## Log\n${VERDICT_ACCEPTED}\n`)).toBe(
            0,
        );
    },
    () => {
        expect(
            reopenings(
                history(["t1", "open"], ["t2", "in-progress"], ["t3", "done"]),
            ),
        ).toBe(0);
        expect(reopenings(history(["t1", "done"], ["t2", "done"]))).toBe(0);
        expect(
            reopenings(history(["t1", "done"], ["t2", null])),
            "a deletion leaves done",
        ).toBe(1);
        expect(rework([], "## Log\n")).toBe(0);
        expect(
            rework([], "## Log\n- 2026-12-03T10:00Z judged it again\n"),
        ).toBe(0);
    },
);

verifies(
    "rejectedVerdictsAreCountedFromTheLog",
    () => {
        const body = `## Log\n${VERDICT_REJECTED}\n${VERDICT_ACCEPTED}\n${VERDICT_REJECTED}\n`;
        expect(rejected(body)).toBe(2);
        expect(verdicts(body)).toEqual(["rejected", "accepted", "rejected"]);
    },
    () => {
        expect(
            rejected("## Log\n- 2026-12-03T10:00Z the verdict was rejected\n"),
        ).toBe(0);
        expect(
            rejected(
                "## Log\n- 2026-12-03T10:00Z verdict rejected by someone\n",
            ),
        ).toBe(0);
        expect(
            rejected(`## Description\n${VERDICT_REJECTED}\n## Log\n`),
            "outside the Log",
        ).toBe(0);
        expect(rejected("")).toBe(0);
    },
);

verifies(
    "changeFailureRateIsDoneItemsWithALinkedProblemReport",
    () => {
        expect(
            escapedDefects([
                ["2026-12-03-item", { type: "work-item", state: "done" }],
                [
                    "2026-12-03-bug",
                    {
                        type: "problem-report",
                        state: "open",
                        links: ["../work/2026-12-03-item.md"],
                    },
                ],
                [
                    "2026-12-03-bug-2",
                    {
                        type: "problem-report",
                        state: "open",
                        links: ["2026-12-03-item"],
                    },
                ],
            ]),
        ).toEqual({ "2026-12-03-item": 2 });
    },
    () => {
        const bug = {
            type: "problem-report",
            links: ["2026-12-03-item.md"],
        };
        expect(
            escapedDefects([
                ["2026-12-03-item", { type: "work-item", state: "open" }],
                ["2026-12-03-bug", bug],
            ]),
            "the item is not done",
        ).toEqual({});
        const done = [
            "2026-12-03-item",
            { type: "work-item", state: "done" },
        ] as const;
        expect(
            escapedDefects([
                done,
                [
                    "2026-12-03-bug",
                    { type: "problem-report", links: ["2026-12-03-item-2.md"] },
                ],
            ]),
        ).toEqual({ "2026-12-03-item": 0 });
        expect(
            escapedDefects([
                done,
                [
                    "2026-12-03-bug",
                    { type: "work-item", links: ["2026-12-03-item.md"] },
                ],
            ]),
        ).toEqual({ "2026-12-03-item": 0 });
    },
);

verifies(
    "costPerWorkItemIsReadFromEndOfTaskNumbers",
    () => {
        expect(cost(`## Description\n${BLOCK}\n## Log\n`)).toEqual({
            tokens: 150,
            seconds: 90,
        });
    },
    () => {
        expect(
            cost("## Description\nno numbers\n"),
            "absent, never zero",
        ).toBeNull();
        expect(
            cost(BLOCK.replace("tokens_author: 100", "tokens_author: many")),
        ).toBeNull();
        expect(
            cost(BLOCK.replace("tokens_judge: 50\n", "")),
            "a key is missing",
        ).toBeNull();
    },
);

let root = "";
beforeEach(() => {
    root = repository();
});

verifies(
    "metricsAreGeneratedFromRecordsAndHistory",
    () => {
        const result = run(root, "--json");
        expect(result.status, result.stderr).toBe(0);
        const report = JSON.parse(result.stdout);
        expect(report.records).toHaveLength(1);
        const [row] = report.records;
        expect(row.lead_minutes).toBe(30);
        expect(row.rework).toBe(1);
        expect(row.rejected_verdicts).toBe(1);
        expect(row.escaped_defects).toBe(1);
        expect(row.cost).toEqual({ tokens: 150, seconds: 90 });
        expect(report.summary).toMatchObject({
            median_change_lead_minutes: 30,
            change_failure_rate: 1,
            rework_rate: 1,
            rejected_verdict_rate: 0.5,
            deployments: 3,
            deployments_per_week: 3,
        });
        expect(run(root).stdout).toContain("the-item");
        expect(
            readdirSync(root).filter((n) => n !== "work" && n !== ".git"),
            "the task writes no file",
        ).toEqual([]);
    },
    () => {
        expect(run(scratch()).status, "no work/ is no measure").not.toBe(0);
        expect(run(root, "--since", "not-a-date").status).not.toBe(0);
        expect(
            JSON.parse(run(root, "--since", "2026-12-04", "--json").stdout)
                .records,
            "outside the period",
        ).toEqual([]);
    },
);

verifies(
    "deploymentFrequencyIsMergesToTheMainLinePerWeek",
    () => {
        const times = [1, 2, 3, 4].map(
            (d) => `2026-12-0${String(d)}T10:00:00+00:00`,
        );
        expect(perWeek(times), "less than a week counts as one week").toBe(4);
        expect(
            perWeek([...times, "2026-12-14T10:00:00+00:00"]),
            "five deployments over fourteen days",
        ).toBe(2.5);
        expect(perWeek(times, "2026-12-01", "2026-12-14")).toBe(2);
    },
    () => {
        expect(perWeek([])).toBeNull();
        expect(perWeek(["not a time"])).toBeNull();
    },
);

verifies(
    "failedDeploymentRecoveryTimeIsProblemReportOpenedToDone",
    () => {
        expect(
            leadMinutes([
                ["2026-12-03T12:00:00+00:00", "open"],
                ["2026-12-03T14:30:00+00:00", "done"],
            ]),
        ).toBe(150);
        const fixed = record("done", { type: "problem-report" }).replace(
            "## Log",
            "## Evidence\n\nA trace.\n\n## Log",
        );
        commit(root, "2026-12-03-the-bug", fixed, "2026-12-03T14:00:00+00:00");
        expect(JSON.parse(run(root, "--json").stdout).problem_reports).toEqual([
            { record: "2026-12-03-the-bug", recovery_minutes: 120, cost: null },
        ]);
    },
    () => {
        const result = JSON.parse(run(root, "--json").stdout);
        expect(
            result.problem_reports,
            "a report that is not done has no recovery time",
        ).toEqual([
            {
                record: "2026-12-03-the-bug",
                recovery_minutes: null,
                cost: null,
            },
        ]);
        expect(
            result.summary.median_failed_deployment_recovery_minutes,
        ).toBeNull();
    },
);

const MONDAY = "2026-12-07";
const seriesFile = (dir: string): string =>
    readFileSync(join(dir, "metrics", "series.csv"), "utf8");

verifies(
    "metricsSeriesHoldsOneLinePerWeekPerMeasure",
    () => {
        const { week, monday, sunday } = lastCompleteWeek(MONDAY);
        expect([week, monday, sunday]).toEqual([
            "2026-W49",
            "2026-11-30",
            "2026-12-06",
        ]);
        const totals = {
            ...Object.fromEntries(SERIES_MEASURES.map(([, key]) => [key, 1])),
            change_failure_rate: null,
        };
        const lines = seriesLines("", week, totals);
        expect(lines[0]).toBe(SERIES_HEADER);
        expect(lines).toHaveLength(1 + SERIES_MEASURES.length);
        expect(lines).toContain("2026-W49,deployment_frequency,1,,1");
        expect(lines, "no value is an empty value").toContain(
            "2026-W49,change_failure_rate,,,1",
        );
        const written = appendSeries(root, "metrics/series.csv", MONDAY);
        expect(written[0]).toBe(SERIES_HEADER);
        expect(appendSeries(root, "metrics/series.csv", MONDAY)).toEqual([]);
        expect(seriesFile(root).split("deployment_frequency")).toHaveLength(2);
        const again = run(
            root,
            "--series",
            "metrics/series.csv",
            "--today",
            "2026-12-14",
        );
        expect(again.status).toBe(0);
        expect(seriesFile(root)).toContain("2026-W50,rework_rate");
    },
    () => {
        const totals = Object.fromEntries(
            SERIES_MEASURES.map(([, key]) => [key, 1]),
        );
        const lines = seriesLines(
            "2026-W49,rework_rate,0.5,,1\n",
            "2026-W49",
            totals,
        );
        expect(lines, "held, not written again").not.toContain(
            "2026-W49,rework_rate,1,,1",
        );
        expect(lines, "the header is written once").not.toContain(
            SERIES_HEADER,
        );
    },
);

const SECURITY =
    '{"critical": 0, "high": 2, "medium": 5, "low": 1, "median_days_to_patch": 6.5, "libyear": 3.25}';

pair(
    "test_metrics_series_holds_one_line_per_week_per_measure_security_measures",
    () => {
        const written = appendSeries(
            root,
            "metrics/series.csv",
            MONDAY,
            SECURITY,
        );
        expect(written).toContain("2026-W49,open_vulnerabilities_high,2,,1");
        expect(written, "zero is a value").toContain(
            "2026-W49,open_vulnerabilities_critical,0,,1",
        );
        expect(written).toContain("2026-W49,median_days_to_patch,6.5,,1");
        expect(written).toContain("2026-W49,libyear,3.25,,1");
        expect(
            appendSeries(root, "metrics/series.csv", MONDAY, SECURITY),
        ).toEqual([]);
        const gaps = securityTotals('{"high": 1}');
        expect(gaps["libyear"]).toBeNull();
        expect(
            seriesLines("", "2026-W49", gaps, SECURITY_MEASURES),
            "never zero",
        ).toContain("2026-W49,libyear,,,1");
        expect(
            appendSeries(root, "metrics/other.csv", MONDAY).some((l) =>
                l.includes("libyear"),
            ),
        ).toBe(false);
    },
    () => {
        for (const text of [
            "[]",
            '{"high": -1}',
            '{"libyear": "3"}',
            '{"low": true}',
            "{",
        ])
            expect(() => securityTotals(text), text).toThrow();
        writeFileSync(join(root, "bad.json"), '{"high": -1}');
        const ran = run(
            root,
            "--series",
            "metrics/series.csv",
            "--security",
            join(root, "bad.json"),
        );
        expect(ran.status).toBe(1);
        expect(ran.stderr).toContain("non-negative");
    },
);

function commitAll(dir: string, message: string): void {
    git(dir, "add", "-A");
    git(dir, "commit", "-q", "-m", message);
}

verifies(
    "metricsSeriesIsAppendOnly",
    () => {
        appendSeries(root, "metrics/series.csv", MONDAY);
        commitAll(root, "series");
        appendSeries(root, "metrics/series.csv", "2026-12-14");
        commitAll(root, "series 2");
        expect(seriesFaults(root, "metrics/series.csv")).toEqual([]);
        expect(
            seriesFaults(root, "metrics/absent.csv"),
            "no file, no fault",
        ).toEqual([]);
        const checked = run(root, "--check-series", "metrics/series.csv");
        expect(checked.status, checked.stderr).toBe(0);
    },
    () => {
        appendSeries(root, "metrics/series.csv", MONDAY);
        commitAll(root, "series");
        const path = join(root, "metrics", "series.csv");
        writeFileSync(
            path,
            readFileSync(path, "utf8").replace(
                "deployment_frequency,3",
                "deployment_frequency,9",
            ),
        );
        commitAll(root, "a past value changed");
        expect(
            seriesFaults(root, "metrics/series.csv"),
            "a changed line is a fault",
        ).not.toEqual([]);
        expect(
            run(root, "--check-series", "metrics/series.csv").status,
        ).not.toBe(0);
        expect(deletions("@abc\n0\t0\tx\n")).toEqual([]);
        expect(deletions("@abc\n2\t1\tmetrics/series.csv\n")).toEqual([
            ["abc", "1"],
        ]);
        expect(existsSync(path)).toBe(true);
    },
);
