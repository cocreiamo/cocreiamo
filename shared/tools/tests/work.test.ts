import { commandRunner } from "../../core/src/process.ts";
import { mkdirSync, mkdtempSync, readFileSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

import { expect } from "vitest";

import { fitness, verifies } from "../../core/src/testing.ts";
import {
    claim,
    claimedText,
    costOfDelayFaults,
    indexFaults,
    indexText,
    parse,
    pushCommand,
    recordFaults,
    trailerFaults,
} from "../../core/src/work.ts";

const GOOD = `---
type: work-item
state: open
owner: platform
assignee:
author: platform / instance-1 (sonnet) from .github
created: "2026-12-03"
priority: high
links: []
touches: []
value: 8
time-criticality: 3
risk-reduction: 5
size: 2
---

# A title

## Description

Text.

## Log

- 2026-12-03T00:00Z opened
`;
const STEM = "2026-12-03-a-title";

const bad = (text: string): void => {
    expect(recordFaults(STEM, text).length).toBeGreaterThan(0);
};
const good = (text: string): void => {
    expect(recordFaults(STEM, text)).toEqual([]);
};
const WHO = "platform / instance-1 (sonnet)";
const NOW = new Date("2026-12-03T10:00:00Z");

verifies(
    "workRecordsWellFormed",
    () => {
        expect(recordFaults(STEM, GOOD)).toEqual([]);
        // the formatter wraps a one-path list that passes 80 characters over three lines
        const path =
            "mise-tasks/work/a/long/path/to/a/file/that/passes/eighty/characters.py";
        const wrapped = GOOD.replace(
            "touches: []",
            `touches:\n  [\n    "${path}",\n  ]`,
        );
        expect(recordFaults(STEM, wrapped)).toEqual([]);
        expect(parse(wrapped)?.fields["touches"]).toEqual([path]);
    },
    () => {
        good(GOOD);
        expect(recordFaults("Bad_Name", GOOD).length).toBeGreaterThan(0);
        bad(GOOD.replace("type: work-item", "type: task"));
        bad(GOOD.replace("state: open", "state: closed"));
        bad(GOOD.replace("owner: platform\n", ""));
        bad(GOOD.replace('2026-12-03"', '2026-12-04"'));
        bad(GOOD.replace("priority: high", "priority: urgent"));
        bad(GOOD.replace("touches: []", "tuches: []"));
        bad(GOOD.replace("touches: []", "outcome: output"));
        good(GOOD.replace("touches: []", "outcome: record\ntarget: anima"));
        good(GOOD.replace("state: open", "state: future"));
        bad(GOOD.replace("## Description", "## Text"));
        bad(GOOD.replace("## Log", "## History"));
        bad(`${GOOD}\n## Notes\n`);
        bad("no front matter");
        const progress = GOOD.replace("state: open", "state: in-progress");
        bad(progress);
        good(progress.replace("assignee:", `assignee: ${WHO}`));
        bad(GOOD.replace("assignee:", `assignee: ${WHO}`));
        const problem = GOOD.replace("work-item", "problem-report");
        bad(problem);
        good(problem.replace("## Log", "## Evidence\n\nx\n\n## Log"));
    },
);

const ANOMALY = GOOD.replace("work-item", "problem-report")
    .replace("touches: []", "touches: []\nintegration: sites/page-contract")
    .replace(
        "## Log",
        "## Evidence\n\nx\n\n## Interface\n\nSites expected a page, got none.\n\n## Log",
    );

verifies(
    "anIntegrationAnomalyNamesItsInterface",
    () => {
        expect(recordFaults(STEM, ANOMALY)).toEqual([]);
    },
    () => {
        for (const wrong of [
            ANOMALY.replace("## Interface", "## Other"),
            ANOMALY.replace("sites/page-contract", "Sites"),
            ANOMALY.replace("problem-report", "work-item"),
            ANOMALY.replace("Sites expected a page, got none.\n\n", ""),
        ])
            expect(recordFaults(STEM, wrong).length).toBeGreaterThan(0);
    },
);

verifies(
    "workIndexEqualsGeneratorOutput",
    () => {
        // The records of the real tree are checked by tests/tree/work.test.ts.
        expect(indexFaults([[STEM, GOOD]], false)).toEqual([]);
    },
    () => {
        const records: [string, string][] = [
            [STEM, GOOD],
            [
                "2026-12-02-b",
                GOOD.replace("open", "done")
                    .replace("A title", "B")
                    .replace("2026-12-03", "2026-12-02"),
            ],
        ];
        const expected = indexText(records);
        expect(indexFaults(records, false)).toEqual([]);
        expect(indexFaults(records, true).length).toBeGreaterThan(0);
        expect(
            indexFaults([[STEM, GOOD.replace("open", "nonsense")]], false)
                .length,
        ).toBeGreaterThan(0);
        expect(expected.indexOf("## Open")).toBeLessThan(
            expected.indexOf("## Done"),
        );
        expect(expected).toContain("[A title](2026-12-03-a-title.md)");
    },
);

const fieldsOf = (text: string) => parse(text)?.fields ?? {};

fitness("liveWorkRecordsCarryTheirCostOfDelay", {
    check: (records: readonly (readonly [string, string])[]) => {
        const faults = records.flatMap(([stem, text]) =>
            costOfDelayFaults(stem, fieldsOf(text)),
        );
        // The index lists each state in WSJF order: the record of the higher score comes first.
        const index = indexText(records);
        const order = records
            .map(([stem]) => index.indexOf(`(${stem}.md)`))
            .filter((at) => at >= 0);
        if (order.some((at, i) => i > 0 && at < (order[i - 1] ?? 0)))
            faults.push("the index is not in WSJF order");
        return faults;
    },
    conforming: [
        // WSJF (8 + 3 + 5) / 2 = 8, before (8 + 3 + 5) / 8 = 2.
        [STEM, GOOD],
        ["2026-12-03-b", GOOD.replace("size: 2", "size: 8")],
        // A closed record carries no cost of delay.
        [
            "2026-12-03-c",
            GOOD.replace("state: open", "state: done").replace(
                /value: 8\ntime-criticality: 3\nrisk-reduction: 5\nsize: 2\n/,
                "",
            ),
        ],
    ],
    violating: {
        // The record of WSJF 2 is given before the one of WSJF 8, which the index lists first.
        input: [
            ["2026-12-03-b", GOOD.replace("size: 2", "size: 8")],
            [STEM, GOOD],
            ["2026-12-03-d", GOOD.replace("value: 8\n", "")],
            [
                "2026-12-03-e",
                GOOD.replace("risk-reduction: 5", "risk-reduction: 4"),
            ],
        ],
        violations: [
            "2026-12-03-d.md: missing value, one of 1, 2, 3, 5, 8, 13, 20 (the session proposes it, the founder corrects it)",
            '2026-12-03-e.md: risk-reduction "4" is not one of 1, 2, 3, 5, 8, 13, 20',
            "the index is not in WSJF order",
        ],
    },
});

/** Runs a program and returns its output; throws when it fails. */
function succeed(
    program: string,
    args: readonly string[],
    options: Parameters<typeof commandRunner.run>[2] = {},
): string {
    const result = commandRunner.run(program, args, options);
    if (result.status !== 0)
        throw new Error(
            `${program} ${args.join(" ")} failed: ${result.stderr}`,
        );
    return result.stdout;
}

function git(path: string, ...args: string[]): string {
    return succeed("git", ["-C", path, ...args], {
        stdio: ["ignore", "pipe", "pipe"],
    });
}

/** A bare remote with the record on main, and two clones of it, under a git configuration of its own. */
function remote(): { first: string; second: string; bare: string } {
    const dir = mkdtempSync(join(tmpdir(), "work-"));
    const config = join(dir, "gitconfig");
    writeFileSync(
        config,
        "[user]\n\tname = Test\n\temail = test@example.invalid\n[commit]\n\tgpgsign = false\n[init]\n\tdefaultBranch = main\n",
    );
    process.env["GIT_CONFIG_GLOBAL"] = config;
    process.env["GIT_CONFIG_SYSTEM"] = config;
    const bare = join(dir, "remote.git");
    succeed("git", ["init", "--bare", bare], { stdio: "ignore" });
    const first = join(dir, "first");
    succeed("git", ["clone", bare, first], { stdio: "ignore" });
    mkdirSync(join(first, "work"));
    writeFileSync(join(first, "work", `${STEM}.md`), GOOD);
    git(first, "add", ".");
    git(first, "commit", "-m", "chore: add a record");
    git(first, "push", "origin", "main");
    const second = join(dir, "second");
    succeed("git", ["clone", bare, second], { stdio: "ignore" });
    return { first, second, bare };
}

verifies(
    "workClaimIsAtomicAndNeverForces",
    () => {
        const { first, second, bare } = remote();
        const [status, message] = claim(first, STEM, WHO, NOW);
        expect(status, message).toBe(0);
        const claimed = git(bare, "show", `work/${STEM}:work/${STEM}.md`);
        expect(claimed).toContain("state: in-progress");
        expect(claimed).toContain(`assignee: ${WHO}`);
        expect(claimed).toContain(`claimed by ${WHO}`);
        expect(recordFaults(STEM, claimed)).toEqual([]);
        expect(git(bare, "log", "-1", "--format=%B", `work/${STEM}`)).toContain(
            `Authored-By: ${WHO}`,
        );
        // The second claim of the same record is refused, and nothing is forced.
        const [again, taken] = claim(
            second,
            STEM,
            "platform / instance-2 (sonnet)",
            NOW,
        );
        expect(again).toBe(1);
        expect(taken).toContain("taken");
        const command = pushCommand(`work/${STEM}`);
        expect(
            command.filter((a) => /^(-f|--force|\+|--delete)/.test(a)),
        ).toEqual([]);
        // A push that reaches the remote after the first, from another commit, is rejected.
        const other = join(second, ".cache", "w");
        git(
            second,
            "worktree",
            "add",
            "-b",
            `work/${STEM}`,
            other,
            "origin/main",
        );
        writeFileSync(
            join(other, "work", `${STEM}.md`),
            `${GOOD}- other claim\n`,
        );
        git(other, "commit", "-am", "chore(work): claim a record");
        expect(() => git(other, ...command)).toThrow();
    },
    () => {
        const { first } = remote();
        expect(claim(first, STEM, "not an assignee", NOW)[0]).toBe(2);
        expect(claim(first, "2026-12-03-missing", WHO, NOW)[0]).toBe(1);
        const [status, message] = claim(first, STEM, WHO, NOW);
        expect(status, message).toBe(0);
        // The record is no longer open on its branch; a claim of what is not open is refused.
        const other = join(first, ".cache", "o");
        git(first, "worktree", "add", "-b", "other", other, `work/${STEM}`);
        expect(
            readFileSync(join(other, "work", `${STEM}.md`), "utf8"),
        ).toContain("in-progress");
        expect(claimedText(GOOD, WHO, NOW).split("claimed by").length - 1).toBe(
            1,
        );
        expect(pushCommand("work/x")).not.toEqual(["push", "--force"]);
    },
);

verifies(
    "commitCarriesAuthoredByTrailer",
    () => {
        expect(trailerFaults(`feat: x\n\nAuthored-By: ${WHO}\n`)).toEqual([]);
        expect(
            trailerFaults("feat: x\n\nAssisted-By: platform (sonnet)\n"),
        ).toEqual([]);
    },
    () => {
        for (const message of [
            "feat: x\n",
            "feat: x\n\nAuthored-By: someone\n",
            "feat: x\n\nAssisted-By: platform / run-1 (sonnet)\n",
            `x\n\nAuthored-By: ${WHO}\nAssisted-By: platform (sonnet)\n`,
            "feat: x\n\nAuthored-By: Enabling / i (sonnet)\n",
            `x\n\nAuthored-By: ${WHO}\nAuthored-By: ${WHO}\n`,
            "x\n\nAuthored-by: platform / i (sonnet)\n",
        ])
            expect(trailerFaults(message).length, message).toBeGreaterThan(0);
    },
);
