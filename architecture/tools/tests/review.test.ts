import {
    mkdirSync,
    mkdtempSync,
    readdirSync,
    readFileSync,
    writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

import { expect, test } from "vitest";

import { fitness } from "../../../shared/core/src/testing.ts";
import {
    decisionsOf,
    latestMeasures,
    measuresText,
    ofTheMonth,
    openRisks,
    recordFor,
    recordsOfTheMonth,
    workSummary,
} from "../src/review.ts";
import type { Stored } from "../src/review.ts";
import { run } from "../src/run-review.ts";

const RISK =
    '---\nid: "r"\ntitle: "One risk"\ntype: risk\nstate: open\nowner: founder\n---\n\n# One risk\n';
const CLOSED = RISK.replace("state: open", "state: closed");
const GAP_ITEM =
    '---\ntype: work-item\nstate: open\nowner: founder\nauthor: a\ncreated: "2026-12-03"\n---\n';
const INCIDENT = GAP_ITEM.replace("work-item", "incident").replace(
    "2026-12-03",
    "2026-12-04",
);

test("the measures are the latest row of each measure", () => {
    const rows = [
        { week: "2026-W48", measure: "lead", value: "3" },
        { week: "2026-W49", measure: "lead", value: "2" },
    ];
    expect(latestMeasures(rows)).toEqual([["lead", "2026-W49", "2"]]);
    expect(measuresText(rows)).toContain("lead: 2");
    expect(measuresText([])).toContain("No measure");
});

test("only open risks are listed", () => {
    expect(
        openRisks([
            ["a", RISK],
            ["b", CLOSED],
        ]),
    ).toEqual([["a", "One risk"]]);
});

test("gaps and waiting work are counted", () => {
    const records: Stored[] = [
        ["2026-12-03-gap-one", GAP_ITEM],
        ["2026-12-03-other", GAP_ITEM],
        ["2026-12-03-later", GAP_ITEM.replace("open", "future")],
    ];
    expect(workSummary(records)).toEqual([["2026-12-03-gap-one"], 2, 1]);
});

test("the incidents and decisions of the month are found", () => {
    const records: Stored[] = [
        ["2026-12-04-x", INCIDENT],
        ["2026-11-04-y", INCIDENT.replace("2026-12", "2026-11")],
    ];
    expect(ofTheMonth(records, "2026-12", ["incident"])).toEqual([
        "2026-12-04-x",
    ]);
    expect(decisionsOf(["2026-12-01-a", "2026-11-30-b"], "2026-12")).toEqual([
        "2026-12-01-a",
    ]);
});

const made = recordFor("2026-12-06", [], [], [], []);
const stored = (made ?? ["", ""]) as Stored;

fitness("theMonthlyReviewIsPreparedByAScheduledJob", {
    check: (records: readonly Stored[]) =>
        recordsOfTheMonth(records, "2026-12").slice(1),
    conforming: [stored],
    violating: {
        input: [stored, ["2026-12-07-again", stored[1]]],
        violations: ["2026-12-07-again"],
    },
});

test("a month has one record", () => {
    expect(stored[0]).toMatch(/^2026-12-06-review-of-the-processes/);
    expect(stored[1]).toContain('source: "review:2026-12"');
    expect(recordFor("2026-12-20", [], [], [stored], [])).toBeUndefined();
    expect(recordFor("2027-01-06", [], [], [stored], [])).toBeDefined();
});

test("run writes the record once", () => {
    const root = mkdtempSync(join(tmpdir(), "review-"));
    for (const name of [
        "work",
        "architecture/decisions",
        "architecture/risks",
        "architecture/metrics",
    ])
        mkdirSync(join(root, name), { recursive: true });
    writeFileSync(join(root, "architecture/risks/r.md"), RISK);
    writeFileSync(join(root, "architecture/decisions/2026-12-02-d.md"), "x");
    run(root, "2026-12-06");
    const written = readdirSync(join(root, "work"));
    expect(written).toHaveLength(1);
    const text = readFileSync(join(root, "work", written[0] ?? ""), "utf8");
    expect(text).toContain("One risk");
    expect(text).toContain("2026-12-02-d");
    run(root, "2026-12-07");
    run(root, "2027-01-07", true);
    expect(readdirSync(join(root, "work"))).toHaveLength(1);
});
