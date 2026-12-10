import { expect, test } from "vitest";

import { requirementsOf } from "../../core/src/requirements.ts";
import { testFaults } from "../../core/src/trace.ts";
import {
    nodeTestTitles,
    testTitles,
    titlesOf,
} from "../../core/src/test-titles.ts";
import { mkdirSync, mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

test("the titles of a test file are the literals and the two names of a requirement", () => {
    const text =
        'test("a_case", f);\nvariant("one", f);\nfitness("aNameHere", {});\nverifies("other", f, g);\n';
    expect([...titlesOf(text)].toSorted()).toEqual([
        "a_case",
        "one",
        "test_a_name_here",
        "test_a_name_here_detects_violation",
        "test_other",
        "test_other_detects_violation",
    ]);
});

test("a test verification with no title and no pending entry is a fault", () => {
    const titles = new Set(["test_a"]);
    expect(
        testFaults(["test_a", "test_b", "test_c"], titles, new Set(["test_c"])),
    ).toEqual(["test_b: no test of the tree has this title"]);
});

test("a requirement written with an identifier before its name is read", () => {
    const dir = mkdtempSync(join(tmpdir(), "req-"));
    mkdirSync(dir, { recursive: true });
    writeFileSync(
        join(dir, "m.sysml"),
        "requirement <'R42'> aThing {\n}\nrequirement bThing : X {\n}\n",
    );
    expect(requirementsOf(dir).map((r) => r.name)).toEqual([
        "aThing",
        "bThing",
    ]);
});

test("the titles of the tree include the tests of the node:test runner", () => {
    const dir = mkdtempSync(join(tmpdir(), "titles-"));
    writeFileSync(join(dir, "a.test.ts"), 'test("test_one", f);\n');
    writeFileSync(join(dir, "b.node-test.ts"), 'test("test_two", f);\n');
    writeFileSync(join(dir, "c.ts"), 'test("test_three", f);\n');
    expect([...testTitles(dir)].toSorted()).toEqual(["test_one", "test_two"]);
});

test("the titles of the node:test runner alone are those of its files", () => {
    const dir = mkdtempSync(join(tmpdir(), "titles-"));
    writeFileSync(join(dir, "a.test.ts"), 'test("test_one", f);\n');
    writeFileSync(join(dir, "b.node-test.ts"), 'test("test_two", f);\n');
    expect([...nodeTestTitles(dir)]).toEqual(["test_two"]);
});
