// Contract test: the one text the lots tool still reads is the hunk header of a patch (the `patch`
// field of the platform's file list is a unified diff). It runs the real `git diff` in a temp dir
// and checks that the lines the tool believes are shown are the lines the diff adds or keeps.
import { mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { expect, test } from "vitest";

import { capture } from "../../../core/src/index.ts";
import { newSideLines } from "../../../core/src/lots.ts";

test("the new side of a real unified diff is what the tool places findings on", () => {
    const dir = mkdtempSync(join(tmpdir(), "lots-contract-"));
    try {
        const git = (...args: string[]): string =>
            capture("git", ["-c", "core.hooksPath=/dev/null", ...args], {
                cwd: dir,
            });
        git("init", "-q");
        const old = Array.from(
            { length: 30 },
            (_, n) => `line ${String(n + 1)}`,
        );
        writeFileSync(join(dir, "f.txt"), `${old.join("\n")}\n`);
        git("add", "f.txt");
        git(
            "-c",
            "user.name=t",
            "-c",
            "user.email=t@example.test",
            "commit",
            "-q",
            "--no-gpg-sign",
            "-m",
            "base",
        );
        const next = [
            ...old.slice(0, 9),
            "added",
            ...old.slice(10, 24),
            "x",
            "y",
            ...old.slice(24),
        ];
        writeFileSync(join(dir, "f.txt"), `${next.join("\n")}\n`);
        const diff = git("diff", "--no-color", "-U1", "f.txt");
        const patch = diff.slice(diff.indexOf("@@"));
        const shown = newSideLines(patch);
        expect(shown.has(10)).toBe(true);
        expect(shown.has(25)).toBe(true);
        expect(shown.has(26)).toBe(true);
        expect(shown.has(1)).toBe(false);
        expect(shown.has(18)).toBe(false);
        expect(Math.max(...shown)).toBeLessThanOrEqual(next.length);
        expect(next[9]).toBe("added");
    } finally {
        rmSync(dir, { recursive: true, force: true });
    }
});
