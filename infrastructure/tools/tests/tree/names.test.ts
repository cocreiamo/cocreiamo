// The real units of infrastructure/: no name that shared/facts or names.cue owns is written in them.
import { commandRunner } from "../../../../shared/core/src/process.ts";
import { readFileSync } from "node:fs";
import { join, resolve } from "node:path";

import { expect, test } from "vitest";

import { handWrittenNames } from "../../src/names/hand-written.ts";

const folder = resolve(import.meta.dirname, "../../..");

function unitFiles(): Record<string, string> {
    const result = commandRunner.run("git", ["ls-files", "*.tf", "*.hcl"], {
        cwd: folder,
    });
    if (result.status !== 0)
        throw new Error(`git ls-files failed: ${result.stderr}`);
    const listed = result.stdout
        .split("\n")
        .filter(
            (file) =>
                file !== "" &&
                !file.includes("/tests/") &&
                !file.startsWith("tools/") &&
                !file.endsWith(".tftest.hcl"),
        );
    return Object.fromEntries(
        listed.map((file) => [file, readFileSync(join(folder, file), "utf8")]),
    );
}

test("the real units hold no name written by hand", () => {
    expect(handWrittenNames(unitFiles())).toEqual([]);
});
