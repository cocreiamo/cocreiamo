// The mutation floors (requirement mutationScoresFollowTheFloor): every package of the fact has its
// generated Stryker configuration, its Vitest configuration of the mutation run and its task, and the
// ratchet fails below the floor and when the score left it behind by more than a point.
import { existsSync, readFileSync } from "node:fs";
import { join } from "node:path";

import { describe, expect, test } from "vitest";

import { facts, parseTomlText } from "../../../core/src/index.ts";
import {
    floorOf,
    mutationScoreOf,
    ratchetFaults,
} from "../../src/lib/ratchet.ts";
import { MONOREPO, ROOT } from "../helpers/model.ts";

/** A report of the mutation-testing-report-schema with mutants of the given statuses. */
function report(...statuses: string[]): string {
    const at = { line: 1, column: 1 };
    return JSON.stringify({
        schemaVersion: "2",
        thresholds: { high: 80, low: 60 },
        files: {
            "a.ts": {
                language: "typescript",
                source: "x",
                mutants: statuses.map((status, index) => ({
                    id: String(index),
                    mutatorName: "m",
                    replacement: "y",
                    location: { start: at, end: { line: 1, column: 2 } },
                    status,
                })),
            },
        },
    });
}

const config = (floor: number): string =>
    JSON.stringify({ thresholds: { high: 80, low: 60, break: floor } });

const faults = (reportText: string, configText: string): string[] =>
    ratchetFaults(mutationScoreOf(reportText), floorOf("stryker", configText));

describe("the mutation floors", () => {
    test("test_mutation_scores_follow_the_floor", () => {
        // Killed and Timeout count as killed; Survived and NoCoverage do not; Ignored is not valid.
        const threeOfFour = report(
            "Killed",
            "Timeout",
            "Killed",
            "Survived",
            "Ignored",
        );
        expect(mutationScoreOf(threeOfFour)).toBe(75);
        expect(faults(threeOfFour, config(75))).toEqual([]);
        expect(faults(threeOfFour, config(74))).toEqual([]);
        expect(faults(threeOfFour, config(76))).toEqual([
            "measure 75.00 is below the floor 76",
        ]);
        expect(faults(threeOfFour, config(70))).toEqual([
            "measure 75.00 is more than 1 above the floor 70: raise the floor to 75 in this change",
        ]);
        expect(faults(threeOfFour, "{}")).toEqual(["no floor is declared"]);
        expect(() => mutationScoreOf("{}", "m.json")).toThrow("m.json: files");
        expect(() => mutationScoreOf(report("Ignored"), "m.json")).toThrow(
            "m.json: files: holds no valid mutant",
        );
    });

    test("test_mutation_scores_follow_the_floor_every_package_is_measured", () => {
        const tasks = (
            parseTomlText(
                "shared/mise.toml",
                readFileSync(join(ROOT, "mise.toml"), "utf8"),
            ) as { tasks: Record<string, { dir?: string; run?: string[] }> }
        ).tasks;
        const packages = Object.entries(facts.mutation);
        expect(packages.length).toBeGreaterThan(0);
        for (const [pkg, { floor }] of packages) {
            const folder = join(MONOREPO, pkg);
            const generated = readFileSync(
                join(folder, "stryker.config.json"),
                "utf8",
            );
            expect(floorOf("stryker", generated), pkg).toBe(floor);
            expect(
                existsSync(join(folder, "vitest.mutation.config.ts")),
                pkg,
            ).toBe(true);
            const name = pkg.replace(/^shared\//, "");
            const task = tasks[`mutation:check-${name}`];
            expect(task?.dir, pkg).toBe(`{{config_root}}/${name}`);
            expect(task?.run?.join("\n"), pkg).toContain('ratchet.ts" stryker');
        }
    });
});
