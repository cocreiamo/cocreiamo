// The TypeScript half of commentsHoldNoDeadCodeOrUnownedTodo: Oxlint reads the comments of every
// TypeScript file (`oxlint --deny-warnings .` of the root checks) with the rule of
// src/oxlint/comments.ts. Each case is given to the real Oxlint with the root configuration.
import { spawnSync } from "../../../core/src/process.ts";
import { mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";

import { expect, test } from "vitest";

const CONFIG = resolve(import.meta.dirname, "../../../../.oxlintrc.json");

/** What Oxlint reports for one TypeScript text, with the configuration of the repository. */
function lint(text: string): string {
    const dir = mkdtempSync(join(tmpdir(), "comments-oxlint-"));
    try {
        writeFileSync(join(dir, "a.ts"), text);
        const result = spawnSync(
            "oxlint",
            ["-c", CONFIG, "--deny-warnings", join(dir, "a.ts")],
            { encoding: "utf8" },
        );
        return `${String(result.status)}\n${result.stdout}${result.stderr}`;
    } finally {
        rmSync(dir, { recursive: true, force: true });
    }
}

// The comments below are built from parts, so that this file itself passes the check it tests.
const marker = ["TO", "DO"].join("");

test("a TypeScript comment that is code, or a to-do with no id, is refused by Oxlint", () => {
    for (const bad of [
        `// total = compute(values);\nexport const a = 1;\n`,
        `/*\n * return value;\n */\nexport const a = 1;\n`,
        `// ${marker}: tidy this\nexport const a = 1;\n`,
    ]) {
        const out = lint(bad);
        expect(out, bad).toMatch(/^1\n/);
        expect(out, bad).toMatch(/commented-out code|no task or issue id/);
    }
});

test("a TypeScript comment that says why, or a to-do with its id, passes Oxlint", () => {
    for (const good of [
        `// Why: the token expires before the run ends.\nexport const a = 1;\n`,
        `/** The order matters: the lock is taken first. */\nexport const a = 1;\n`,
        `// ${marker}(#12) drop it when the gap is closed\nexport const a = 1;\n`,
        `const s = "// x = 1;";\nexport { s };\n`,
    ])
        expect(lint(good), good).toMatch(/^0\n/);
});
