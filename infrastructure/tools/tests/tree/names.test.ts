// The real units of infrastructure/: no name that shared/facts or names.cue owns is written in them.
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";
import { join, resolve } from "node:path";

import { expect, test } from "vitest";

import { handWrittenNames } from "../../src/names/hand-written.ts";

const folder = resolve(import.meta.dirname, "../../..");

function unitFiles(): Record<string, string> {
    const listed = execFileSync("git", ["ls-files", "*.tf", "*.hcl"], {
        cwd: folder,
        encoding: "utf8",
    })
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

test("test_infrastructure_names_come_from_the_facts", () => {
    expect(handWrittenNames(unitFiles())).toEqual([]);
});
