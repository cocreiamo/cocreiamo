// The model directory of the trace is a parameter: fixtures exported by the pilot. A file of its own, apart
// from requirements.test.ts, because each export is a run of the pilot of tens of seconds and the tests of one
// file run one after another: so the sharded jobs of the tests of shared/ can run it beside that file.
import { commandRunner } from "../../../core/src/process.ts";
import { copyFileSync, mkdirSync, mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

import { expect } from "vitest";

import { run as runTrace } from "../../../core/src/trace.ts";
import { pair } from "../helpers/pair.ts";
import { MONOREPO, ROOT } from "../helpers/model.ts";

const temp = (): string => mkdtempSync(join(tmpdir(), "req-"));

const FIXTURE = (source: string): string => `package Fixture {
    private import Traceability::*;
    requirement <'R1'> thing {
        doc /* A thing shall hold. */
        ${source}
    }
}
`;
const FIXTURE_SOURCE =
    '@Source { kind = SourceKind::decision; decision = "2026-11-28-one-way-doors"; }';
const ADR_SOURCE = '@Source { kind = SourceKind::adr; adr = "0015"; }';

function fixtureModel(source: string): string {
    const directory = join(temp(), "other-model");
    mkdirSync(directory, { recursive: true });
    copyFileSync(
        join(ROOT, "requirements", "traceability.sysml"),
        join(directory, "traceability.sysml"),
    );
    writeFileSync(join(directory, "thing.sysml"), FIXTURE(source));
    return directory;
}

pair(
    "a_source_is_read_from_a_fixture_model",
    () => {
        expect(
            runTrace(MONOREPO === ROOT ? ROOT : ROOT, {
                modelDir: fixtureModel(FIXTURE_SOURCE),
            }),
        ).toBe(0);
    },
    () => {
        expect(runTrace(ROOT, { modelDir: fixtureModel("") })).toBe(1);
        const adrModel = fixtureModel(ADR_SOURCE);
        expect(
            runTrace(ROOT, { modelDir: adrModel, adrDir: "no-such-directory" }),
        ).toBe(0);
        const folder = mkdtempSync(join(ROOT, ".cache-adr-"));
        try {
            writeFileSync(join(folder, "0001-other.md"), "x");
            expect(
                runTrace(ROOT, {
                    modelDir: adrModel,
                    adrDir: folder.slice(ROOT.length + 1),
                }),
            ).toBe(1);
            writeFileSync(join(folder, "0015-cache.md"), "x");
            expect(
                runTrace(ROOT, {
                    modelDir: adrModel,
                    adrDir: folder.slice(ROOT.length + 1),
                }),
            ).toBe(0);
        } finally {
            commandRunner.run("rm", ["-rf", folder]);
        }
    },
);
