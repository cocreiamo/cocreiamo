import { mkdirSync, writeFileSync } from "node:fs";
import { join } from "node:path";

import { expect } from "vitest";

import { verifies } from "../../core/src/testing.ts";
import {
    FIELDS,
    registerFaults,
    run,
    type RawEntry,
} from "../src/lib/flaky.ts";
import { dayOf } from "../../core/src/work.ts";
import { tempDir } from "./helpers/work-records.ts";

const day = (value: string): Date => {
    const found = dayOf(value);
    if (found === null) throw new Error(value);
    return found;
};
const TODAY = day("2026-12-10");
const STATES = new Map<string, string>([
    ["2026-12-03-fix-the-race", "open"],
    ["2026-12-03-old", "done"],
]);
const GOOD: Record<string, string> = {
    test: "tests/test_x.py::test_y",
    evidence: "failed 3 of 40 runs, 2026-12-01 to 2026-12-09",
    "work-item": "2026-12-03-fix-the-race",
    registered: "2026-12-03",
    expires: "2026-12-20",
};
const RECORD = (state: string): string => `---
type: work-item
state: ${state}
owner: platform
author: platform / instance-1 (sonnet) from .github
created: "2026-12-03"
---

# A race

## Description

Text.

## Log

- 2026-12-03T00:00Z opened
`;

function faults(changes: Record<string, string | null>): string[] {
    const merged: Record<string, string> = { ...GOOD };
    for (const [key, value] of Object.entries(changes)) {
        if (value === null) delete merged[key];
        else merged[key] = value;
    }
    return registerFaults([merged], TODAY, STATES);
}

verifies(
    "flakyTestsAreRegisteredWithOwnerEvidenceAndExpiry",
    () => {
        expect(registerFaults([GOOD], TODAY, STATES)).toEqual([]);
        expect(registerFaults([], TODAY, STATES)).toEqual([]);
        expect(
            registerFaults([GOOD], TODAY, null),
            "no work/ to look in",
        ).toEqual([]);
        expect(
            faults({ expires: "2026-12-10" }),
            "the last day still holds",
        ).toEqual([]);
        expect(
            run(tempDir(), "tests/flaky.toml", TODAY),
            "no register is empty",
        ).toBe(0);
    },
    () => {
        const bad = (
            changes: Record<string, string | null>,
            why: string,
        ): void => {
            expect(faults(changes).length, why).toBeGreaterThan(0);
        };
        bad({ expires: "2026-12-09" }, "expired");
        for (const field of FIELDS) {
            bad({ [field]: null }, `no ${field}`);
            bad({ [field]: " " }, `blank ${field}`);
        }
        bad({ expires: "soon" }, "not a date");
        bad({ registered: "2026-13-01" }, "not a date");
        bad(
            { registered: "2026-12-11", expires: "2026-12-12" },
            "from the future",
        );
        bad({ expires: "2026-12-02" }, "expires before it was registered");
        expect(faults({ expires: "2027-01-02" }), "30 days exactly").toEqual(
            [],
        );
        bad({ expires: "2027-01-03" }, "31 days");
        bad({ "work-item": "2026-12-03-gone" }, "no such record");
        bad({ "work-item": "2026-12-03-old" }, "a closed item owns nothing");
        expect(
            registerFaults([GOOD, GOOD], TODAY, STATES).length,
            "listed twice",
        ).toBeGreaterThan(0);
        const unknown: RawEntry = { ...GOOD, note: "x" };
        expect(
            registerFaults([unknown], TODAY, STATES).length,
            "unknown field",
        ).toBeGreaterThan(0);

        const root = tempDir();
        mkdirSync(join(root, "work"));
        const record = join(root, "work", "2026-12-03-fix-the-race.md");
        writeFileSync(record, RECORD("open"));
        mkdirSync(join(root, "tests"));
        const register = join(root, "tests", "flaky.toml");
        const entry = Object.entries(GOOD)
            .map(([k, v]) => `${k} = "${v}"`)
            .join("\n");
        writeFileSync(register, `[[flaky]]\n${entry}\n`);
        expect(run(root, "tests/flaky.toml", TODAY)).toBe(0);
        expect(
            run(root, "tests/flaky.toml", day("2026-12-21")),
            "the clock",
        ).toBe(1);
        writeFileSync(record, RECORD("done"));
        expect(run(root, "tests/flaky.toml", TODAY)).toBe(1);
        writeFileSync(register, "[[flaky]\n");
        expect(run(root, "tests/flaky.toml", TODAY), "not TOML").toBe(1);
    },
);
