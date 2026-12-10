import { readdirSync } from "node:fs";
import { join, resolve } from "node:path";

import { expect, test } from "vitest";

import { FileError } from "../../../../shared/core/src/index.ts";
import {
    loadDecision,
    loadLearning,
    loadPostmortem,
    loadRisk,
} from "../../src/records/records.ts";

const root = resolve(import.meta.dirname, "../../..");

function records(kind: string): string[] {
    return readdirSync(join(root, kind))
        .filter((name) => name.endsWith(".md") && name !== "README.md")
        .map((name) => join(root, kind, name));
}

test.each([
    ["decisions", loadDecision],
    ["learnings", loadLearning],
    ["risks", loadRisk],
    ["postmortems", loadPostmortem],
] as const)("every record of %s has the typed shape", (kind, load) => {
    for (const file of records(kind)) load(file);
});

test("the shape of a decision refuses a record without its date and names the field", () => {
    const file = records("learnings")[0] ?? "";
    expect(() => loadDecision(file)).toThrow(FileError);
    expect(() => loadDecision(file)).toThrow(/id|date/);
});
