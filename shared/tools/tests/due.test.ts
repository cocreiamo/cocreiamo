import { commandRunner } from "../../core/src/process.ts";
import { readdirSync, readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";

import { expect, test } from "vitest";

import { pair } from "./helpers/pair.ts";
import { verifies } from "../../core/src/testing.ts";
import { registerFaults, scan, type DueConfig } from "../src/lib/due.ts";
import {
    addEvery,
    dayOf,
    nextRecords,
    parse,
    readRecords,
    recordFaults,
    recordsFaults,
} from "../../core/src/work.ts";
import { makeRepo, record, tempDir } from "./helpers/work-records.ts";

const day = (value: string): Date => {
    const found = dayOf(value);
    if (found === null) throw new Error(value);
    return found;
};
const TODAY = day("2026-12-03");
const BIN = join(import.meta.dirname, "../src/bin/due-scan.ts");

const DEADLINES = `# Deadlines. A comment line.
- what: domain 1, registered at a registrar, auto-renew
  tenant: hidden-quartz
  expires: 2026-12-26
  renew: check that the renewal happened
- what: a token with no near end
  expires: 2027-10-29
  renew: rotate it
`;
const ROTATIONS = `- what: signing key of an App
  rotated: 2026-06-01
  every: 6 months
  renew: generate a new key
`;
const DISPENSATIONS = `# Dispensations

- **Old base image** is kept for the legacy build. Ends: 2026-12-20
- A dispensation with no end is no one's concern here.
`;
const FLAKY = `[[flaky]]
test = "tests/test_x.py::test_y"
evidence = "failed 3 of 40 runs"
work-item = "2026-12-01-fix-the-race"
registered = "2026-12-01"
expires = "2026-12-08"
`;
const WAITS =
    "## Description\n\nWhen: 2026-11-04-gate\n\n## Log\n\n- 2026-11-03T00:00Z opened\n";

function writeScan(root: string, today = TODAY, config: DueConfig = {}) {
    const made = scan(root, config, today);
    for (const [stem, content] of made)
        writeFileSync(join(root, "work", `${stem}.md`), content);
    return made;
}

const fieldsOf = (content: string): Record<string, unknown> =>
    parse(content)?.fields ?? {};
const sourcesOf = (made: readonly (readonly [string, string])[]): string[] =>
    made.map(([, content]) => String(fieldsOf(content)["source"])).toSorted();

function runScan(root: string, ...args: string[]) {
    return commandRunner.run(process.execPath, [BIN, "--root", root, ...args]);
}

verifies(
    "dueDatesBecomeWorkItems",
    () => {
        const root = makeRepo(
            tempDir(),
            {
                "deadlines.yaml": DEADLINES,
                "rotations.yaml": ROTATIONS,
                "strategy/dispensations.md": DISPENSATIONS,
                "tests/flaky.toml": FLAKY,
            },
            [
                record("2026-11-01-late", "open", 'due: "2026-11-20"\n'),
                record("2026-11-02-later", "future", 'due: "2026-12-10"\n'),
                record("2026-11-03-waits", "future", "", WAITS),
                record("2026-11-04-gate", "done"),
            ],
        );
        const made = writeScan(root);
        expect(sourcesOf(made)).toEqual([
            "deadline:domain-1-registered-at-a-registrar-auto-renew-hidden-quartz:2026-12-26",
            "dispensation:old-base-image-is-kept-for-the-legacy-build:2026-12-20",
            "due:2026-11-02-later:2026-12-10",
            "flaky:tests-test-x-py-test-y:2026-12-08",
            "overdue:2026-11-01-late:2026-11-20",
            "rotation:signing-key-of-an-app:2026-12-01",
            "when:2026-11-03-waits",
        ]);
        expect(
            recordsFaults(readRecords(root)),
            "every record is well formed",
        ).toEqual([]);
        const kinds = new Map(
            made.map(([, content]) => {
                const fields = fieldsOf(content);
                return [
                    String(fields["source"]).split(":")[0],
                    fields["type"],
                ] as const;
            }),
        );
        expect(kinds.get("overdue")).toBe("problem-report");
        expect(kinds.get("rotation"), "its date has passed").toBe(
            "problem-report",
        );
        expect(kinds.get("deadline")).toBe("work-item");
    },
    () => {
        const root = makeRepo(
            tempDir(),
            { "deadlines.yaml": DEADLINES.replace("2026-12-26", "2027-03-01") },
            [record("2026-11-03-waits", "future", "", WAITS)],
        );
        expect(
            writeScan(root),
            "nothing is within 30 days, the gate is not named",
        ).toEqual([]);
        expect(
            scan(root, { deadlines: { "lead-days": 120 } }, TODAY).length,
            "the lead time",
        ).toBeGreaterThan(0);
        expect(
            scan(root, { deadlines: { enabled: false } }, day("2027-02-20")),
        ).toEqual([]);
        writeFileSync(
            join(root, "work", "2026-11-04-gate.md"),
            record("2026-11-04-gate", "open")[1],
        );
        expect(
            writeScan(root),
            "a gate that is not done opens nothing",
        ).toEqual([]);
    },
);

verifies(
    "dueScanIsIdempotent",
    () => {
        const root = makeRepo(tempDir(), { "deadlines.yaml": DEADLINES });
        const first = writeScan(root);
        expect(first.length).toBe(1);
        expect(writeScan(root)).toEqual([]);
        expect(
            writeScan(root, day("2026-12-04")),
            "another day, the same source",
        ).toEqual([]);
        const path = join(root, "work", `${first[0]?.[0]}.md`);
        writeFileSync(
            path,
            readFileSync(path, "utf8").replace("state: open", "state: done"),
        );
        expect(
            writeScan(root, day("2026-12-05")),
            "a closed record is dealt with",
        ).toEqual([]);
        expect(runScan(root).status).toBe(0);
    },
    () => {
        const root = makeRepo(tempDir(), { "deadlines.yaml": DEADLINES });
        writeScan(root);
        writeFileSync(
            join(root, "deadlines.yaml"),
            DEADLINES.replace("2026-12-26", "2026-12-27"),
        );
        expect(
            writeScan(root).length,
            "a date that moves is a new occurrence",
        ).toBe(1);
        expect(
            writeScan(root, TODAY, { "lead-days": 0 }),
            "the lead time is a parameter",
        ).toEqual([]);
        const stems = readRecords(root).map(([stem]) => stem);
        expect(stems.length).toBe(new Set(stems).size);
        expect(stems.length).toBe(2);
    },
);

verifies(
    "closedRecurringRecordGetsItsNextOccurrence",
    () => {
        const [stem, content] = record(
            "2026-09-01-rotate-the-key",
            "done",
            'due: "2026-12-01"\nevery: P3M\n',
        );
        const root = makeRepo(tempDir(), {}, [[stem, content]]);
        const made = nextRecords(readRecords(root), TODAY);
        expect(made.length).toBe(1);
        const fields = fieldsOf(made[0]?.[1] ?? "");
        expect(fields["due"], "counted from the due date").toBe("2027-03-01");
        expect(fields["every"]).toBe("P3M");
        expect(fields["state"]).toBe("open");
        expect(fields["source"]).toBe(`next:${stem}`);
        expect(recordFaults(made[0]?.[0] ?? "", made[0]?.[1] ?? "")).toEqual(
            [],
        );
        expect(made[0]?.[1]).toContain("Do it.");
        const workTool = join(import.meta.dirname, "../src/bin/work-tool.ts");
        const next = [
            workTool,
            "next",
            "--root",
            root,
            "--today",
            "2026-12-03",
        ];
        const ran = commandRunner.run(process.execPath, next, {
            stdio: "pipe",
        });
        if (ran.status !== 0)
            throw new Error(
                `${process.execPath} ${next.join(" ")} failed: ${ran.stderr}`,
            );
        expect(nextRecords(readRecords(root), TODAY), "written once").toEqual(
            [],
        );
        expect(addEvery(day("2026-01-31"), "1 month")).toEqual(
            day("2026-02-28"),
        );
        expect(addEvery(day("2026-11-30"), "P1Y2M")).toEqual(day("2028-01-30"));
        expect(addEvery(day("2026-12-03"), "2 weeks")).toEqual(
            day("2026-12-17"),
        );
    },
    () => {
        const extra = 'due: "2026-12-01"\nevery: P3M\n';
        for (const state of ["open", "dropped", "in-progress"])
            expect(
                nextRecords(
                    [record("2026-09-01-rotate-the-key", state, extra)],
                    TODAY,
                ),
                state,
            ).toEqual([]);
        expect(
            nextRecords([record("2026-09-01-x", "done")], TODAY),
            "no every",
        ).toEqual([]);
        expect(
            nextRecords(
                [record("2026-09-01-x", "done", "every: P3M\n")],
                TODAY,
            ),
        ).toEqual([]);
        const chain = [record("2026-09-01-x", "done", extra)];
        const [first] = nextRecords(chain, TODAY);
        expect(first).toBeDefined();
        const [name, content] = first ?? ["", ""];
        const closed = content.replace("state: open", "state: done");
        const [again] = nextRecords(
            [...chain, [name, closed]],
            day("2027-03-02"),
        );
        expect(fieldsOf(again?.[1] ?? "")["due"], "the chain goes on").toBe(
            "2027-06-01",
        );
    },
);

verifies(
    "workDueAndEveryAreValid",
    () => {
        for (const good of [
            "P3M",
            "P1Y",
            "P2W",
            "P10D",
            "3 months",
            "1 year",
            "10 days",
            "1 week",
        ]) {
            const [stem, content] = record(
                undefined,
                "open",
                `due: "2026-12-26"\nevery: "${good}"\n`,
            );
            expect(recordFaults(stem, content), good).toEqual([]);
        }
    },
    () => {
        for (const extra of [
            'due: "26/12/2026"\n',
            'due: "2026-02-30"\n',
            'due: "2026-12-26"\nevery: soon\n',
            'due: "2026-12-26"\nevery: P0D\n',
            'due: "2026-12-26"\nevery: PT5M\n',
            "every: P3M\n",
            'source: ""\n',
        ]) {
            const [stem, content] = record(undefined, "open", extra);
            expect(recordFaults(stem, content).length, extra).toBeGreaterThan(
                0,
            );
        }
    },
);

pair(
    "test_due_scan_reminds_again_at_seven_days",
    () => {
        const root = makeRepo(tempDir(), { "deadlines.yaml": DEADLINES });
        expect(
            writeScan(root, day("2026-12-03")).length,
            "the first, 23 days before",
        ).toBe(1);
        expect(
            writeScan(root, day("2026-12-18")),
            "8 days before: not yet",
        ).toEqual([]);
        const again = writeScan(root, day("2026-12-19"));
        expect(again.length, "7 days before, the first is still open").toBe(1);
        const fields = fieldsOf(again[0]?.[1] ?? "");
        expect(String(fields["source"]).endsWith(":2026-12-26:7d")).toBe(true);
        expect(fields["priority"]).toBe("high");
        expect(writeScan(root, day("2026-12-20")), "once only").toEqual([]);
    },
    () => {
        const root = makeRepo(tempDir(), { "deadlines.yaml": DEADLINES });
        const first = writeScan(root, day("2026-12-03"));
        const path = join(root, "work", `${first[0]?.[0]}.md`);
        writeFileSync(
            path,
            readFileSync(path, "utf8").replace("state: open", "state: done"),
        );
        expect(
            writeScan(root, day("2026-12-20")),
            "a closed record needs no reminder",
        ).toEqual([]);
        const other = makeRepo(tempDir(), { "deadlines.yaml": DEADLINES });
        expect(
            writeScan(other, day("2026-12-20")).length,
            "first seen late: one record",
        ).toBe(1);
    },
);

pair(
    "test_due_scan_files_a_past_deadline_as_a_problem_report",
    () => {
        const root = makeRepo(tempDir(), { "deadlines.yaml": DEADLINES });
        const fields = fieldsOf(
            writeScan(root, day("2026-12-28"))[0]?.[1] ?? "",
        );
        expect(fields["type"]).toBe("problem-report");
        expect(fields["priority"]).toBe("high");
    },
    () => {
        const root = makeRepo(tempDir(), { "deadlines.yaml": DEADLINES });
        const fields = fieldsOf(
            writeScan(root, day("2026-12-20"))[0]?.[1] ?? "",
        );
        expect(fields["type"], "a future date is no report").toBe("work-item");
    },
);

pair(
    "test_due_scan_refuses_a_register_it_cannot_read",
    () => {
        const cases: Record<string, string> = {
            "malformed-date": DEADLINES.replace("2026-12-26", "26/12/2026"),
            "impossible-date": DEADLINES.replace("2026-12-26", "2026-02-31"),
            "no-date": DEADLINES.replace("  expires: 2026-12-26\n", ""),
            "empty-file": "# nothing\n",
        };
        for (const [name, content] of Object.entries(cases)) {
            const root = makeRepo(tempDir(), { "deadlines.yaml": content });
            const result = runScan(root, "--today", "2026-12-03");
            expect(result.status, name).toBe(1);
            expect(result.stderr, name).toContain("deadlines.yaml");
            expect(
                readdirSync(join(root, "work")),
                `${name}: nothing is written`,
            ).toEqual([]);
        }
    },
    () => {
        const root = makeRepo(tempDir(), { "deadlines.yaml": DEADLINES });
        const result = runScan(root, "--today", "2026-12-03");
        expect(result.status).toBe(0);
        expect(result.stderr).toBe("");
        const bare = makeRepo(tempDir(), {});
        expect(
            runScan(bare, "--today", "2026-12-03").status,
            "no register, no error",
        ).toBe(0);
    },
);

test("an absent register is skipped and an empty one is a fault", () => {
    const root = tempDir();
    const config = { deadlines: { file: "infrastructure/deadlines.yaml" } };
    expect(registerFaults(root, config)).toEqual([]);
    makeRepo(root, { "infrastructure/deadlines.yaml": "" });
    expect(registerFaults(root, config).length).toBeGreaterThan(0);
});

test("a date of YAML that the reader turns into a timestamp is still a date of the register", () => {
    const root = makeRepo(tempDir(), {
        "deadlines.yaml": "- what: x\n  expires: 2026-12-26T00:00:00Z\n",
    });
    expect(registerFaults(root, {})).toHaveLength(1);
});
