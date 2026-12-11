import { readdirSync, readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, test } from "vitest";

import { fitness } from "../../../core/src/testing.ts";
import {
    generatedFileOf,
    REGISTERS,
    registerFaults,
} from "../../src/lib/registers.ts";

const ROOT = resolve(import.meta.dirname, "../..", "..", "..");

const folderOf = (folder: string): Record<string, string> =>
    Object.fromEntries(
        readdirSync(resolve(ROOT, folder))
            .filter((name) => name.endsWith(".cue"))
            .map((name) => [
                name,
                readFileSync(resolve(ROOT, folder, name), "utf8"),
            ]),
    );

const real = Object.fromEntries(
    REGISTERS.map((register) => [register.folder, folderOf(register.folder)]),
);

fitness("aRegisterEveryLaneAddsToHoldsOneEntryPerFile", {
    check: registerFaults,
    conforming: real,
    violating: {
        input: {
            "shared/facts/in-house": {
                "schema.cue": "package inhouse\n",
                "a-x.cue": `package inhouse\n\ninHouse: "a/bin/x.ts": {}\ninHouse: "a/bin/y.ts": {}\n`,
                "a-z.cue": `package inhouse\n\ninHouse: "a/src/bin/w.ts": {}\n`,
            },
            generated: {
                "schema.cue": `package generated\n\ngenerated: "a.json": {}\n`,
                "b.json.cue": `package generated\n\ngenerated: "c/b.json": {}\n`,
            },
            ".github/pipeline": {
                "vocab.cue": "package pipeline\n\n#Workflow: {}\n",
                "checks.cue": `package pipeline\n\nworkflows: "check": checkWorkflow\n\nworkflows: "ci": ciWorkflow\n`,
                "plan.cue": `package pipeline\n\nworkflows: "apply": applyWorkflow\n`,
            },
        },
        violations: [
            "shared/facts/in-house/a-x.cue holds 2 entries, not one",
            "shared/facts/in-house/a-z.cue holds the entry of a/src/bin/w.ts, which belongs in a-w.cue",
            "generated/b.json.cue holds the entry of c/b.json, which belongs in c-b.json.cue",
            "generated/schema.cue holds an entry; the schema holds none",
            ".github/pipeline/checks.cue holds 2 entries, not one",
            ".github/pipeline/plan.cue holds the entry of apply, which belongs in apply.cue",
        ],
    },
});

describe("the registers of one entry per file", () => {
    test("every register has its folder", () => {
        for (const register of REGISTERS)
            expect(Object.keys(real[register.folder] ?? {})).not.toEqual([]);
    });
    test("a generated file's entry is named from its path, an interpolation by its name", () => {
        expect(generatedFileOf(".github/workflows/\\(name).yml")).toBe(
            "github-workflows-name.yml.cue",
        );
        expect(generatedFileOf("shared/core/src/generated/facts.ts")).toBe(
            "shared-core-src-generated-facts.ts.cue",
        );
    });
});
