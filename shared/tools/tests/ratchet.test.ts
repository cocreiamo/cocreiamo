// The ratchet of a coverage floor: a measure below the floor fails, and so does one that left it behind
// by more than a point (requirement coverageFloorsFollowTheMeasure).
import { writeFileSync, rmSync } from "node:fs";
import { join, resolve } from "node:path";
import { spawnSync } from "../../core/src/process.ts";
import { afterEach, describe, expect, test } from "vitest";

import {
    floorOf,
    measuredOf,
    ratchetFaults,
    SLACK,
} from "../src/lib/ratchet.ts";
import { scratch } from "./helpers/scratch-repo.ts";

const BIN = resolve(import.meta.dirname, "..", "src", "bin", "ratchet.ts");
const made: string[] = [];
afterEach(() => {
    for (const path of made.splice(0))
        rmSync(path, { recursive: true, force: true });
});

const ratchet = (...args: string[]) =>
    spawnSync(process.execPath, [BIN, ...args], { encoding: "utf8" });

describe("the ratchet of a coverage floor", () => {
    test("a measure within a point of the floor is not a fault", () => {
        expect(SLACK).toBe(1);
        expect(ratchetFaults(98.41, 98)).toEqual([]);
        expect(ratchetFaults(98.0, 98)).toEqual([]);
        expect(ratchetFaults(99.0, 98)).toEqual([]);
    });

    test("a measure below the floor, a floor left behind and no floor are each a fault", () => {
        expect(ratchetFaults(97.9, 98), "below the floor").toEqual([
            "coverage 97.90 is below the floor 98",
        ]);
        expect(ratchetFaults(99.1, 98), "a floor left behind").toEqual([
            "coverage 99.10 is more than 1 above the floor 98: raise the floor to 99 in this change",
        ]);
        expect(ratchetFaults(90.0, undefined), "no floor").toEqual([
            "no coverage floor is declared",
        ]);
    });

    test("the measure of istanbul and of coverage.py are read from their own fields", () => {
        expect(
            measuredOf("vitest", '{"total": {"statements": {"pct": 94.05}}}'),
        ).toBe(94.05);
        expect(
            measuredOf("pytest", '{"totals": {"percent_covered": 78.4}}'),
        ).toBe(78.4);
        expect(() => measuredOf("vitest", '{"totals": {}}', "r.json")).toThrow(
            "r.json: total.statements.pct: must be a number",
        );
    });

    test("the floor is read from the configuration of vitest or from the TOML of coverage.py", () => {
        expect(
            floorOf("vitest", "coverage: { thresholds: { statements: 94 } }"),
        ).toBe(94);
        expect(floorOf("vitest", "test: {}")).toBeUndefined();
        expect(
            floorOf("pytest", "[tool.coverage.report]\nfail_under = 50\n"),
        ).toBe(50);
        expect(floorOf("pytest", "")).toBeUndefined();
    });

    test("the command fails when the floor is behind the measure and passes when it follows it", () => {
        const directory = scratch();
        made.push(directory);
        const report = join(directory, "r.json");
        const config = join(directory, "c.js");
        writeFileSync(report, '{"total": {"statements": {"pct": 94.05}}}');
        writeFileSync(config, "coverage: { thresholds: { statements: 90 } }");
        expect(ratchet("vitest", report, config).status).toBe(1);
        writeFileSync(config, "coverage: { thresholds: { statements: 94 } }");
        expect(ratchet("vitest", report, config).status).toBe(0);
        expect(ratchet().status).toBe(2);
    });
});
