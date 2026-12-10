// The comments of the repository (skills/writing-comments/SKILL.md). The logic is in
// src/lib/comments-check.ts, a function of its inputs; the companion feeds it wrong comments.
import { commandRunner } from "../../../core/src/process.ts";
import { resolve } from "node:path";

import { expect } from "vitest";

import { verifies } from "../../../core/src/testing.ts";
import {
    checkRepository,
    commentFaults,
    SYNTAX,
    type Syntax,
} from "../../src/lib/comments-check.ts";
import { scratchRepo, write } from "../helpers/scratch-repo.ts";

const ENTRY = resolve(import.meta.dirname, "../../src/bin/comments-check.ts");
const MONOREPO = resolve(import.meta.dirname, "../../../..");

function whats(
    name: string,
    text: string,
    syntaxes: readonly Syntax[],
): string[] {
    return commentFaults(name, text, syntaxes).map((fault) => fault.what);
}

function syntaxOf(name: string): readonly Syntax[] {
    return SYNTAX["." + (name.split(".")[1] ?? "")] ?? [];
}

verifies(
    "commentsHoldNoDeadCodeOrUnownedTodo",
    () => {
        const { faults, read } = checkRepository(MONOREPO);
        expect(faults).toEqual([]);
        expect(read).toBeGreaterThan(0);
    },
    () => {
        // The comments below are built from parts, so that this file itself passes the check it tests.
        const marker = ["TO", "DO"].join("");
        const good: Record<string, string> = {
            "a.py": "# Why: the order matters, the token expires first.\nx = 1\n",
            "b.py": `x = 1  # ${marker}(#12) drop it when the gap is closed\n`,
            "c.py": 's = "# not a comment"\n',
            "d.sh": '#!/usr/bin/env bash\n#MISE description="x"\n# shellcheck disable=SC2086\n',
            "e.sysml":
                "/* The model. */\n// A pointer to requirements/requirements-model.md.\n",
            "f.yml": "# Note: this is read by the runner.\na: 1\n",
        };
        for (const [name, text] of Object.entries(good))
            expect(whats(name, text, syntaxOf(name)), name).toEqual([]);

        const bad: Record<string, [string, string]> = {
            "a.py": [`# ${marker}: tidy this\n`, "no task or issue id"],
            "b.py": [`x = 1  # FIX${"ME"} later\n`, "no task or issue id"],
            "c.py": ["# result = compute(value)\n", "commented-out code"],
            "d.py": ["# import os\n", "commented-out code"],
            "e.py": ["# def run(a):\n", "commented-out code"],
            "f.sh": ["# rm -rf out && mkdir out\n", "commented-out code"],
            "g.sh": ["# for f in *; do\n", "commented-out code"],
            "h.sysml": ["// attribute maxX = 5;\n", "commented-out code"],
            "i.yml": [`# ${marker} the key\n`, "no task or issue id"],
            "j.toml": [`# HA${"CK"} to be removed\n`, "no task or issue id"],
        };
        for (const [name, [text, expected]] of Object.entries(bad)) {
            const found = whats(name, text, syntaxOf(name));
            expect(found[0], name).toContain(expected);
        }

        // Through the entry point, on a tree: the fault names the file and line and says what to do.
        const repo = scratchRepo();
        write(repo, "x.py", "ok = 1\n# value = other(1)\n");
        write(repo, "skipped/notes.md", `# ${marker} markdown is not read\n`);
        // What git ignores, and the pointer and vendored directories, are not read.
        write(repo, ".gitignore", "dist/\n");
        for (const directory of ["dist", "shared", "third_party/lib"])
            write(repo, `${directory}/built.py`, "# value = other(2)\n");
        const result = commandRunner.run(process.execPath, [
            ENTRY,
            "--root",
            repo,
        ]);
        expect(result.status).toBe(1);
        expect(result.stdout).toContain("x.py:2: commented-out code");
        expect(result.stdout).toContain("delete it");
        expect(result.stdout).not.toContain("notes.md");
        expect(result.stdout).not.toContain("built.py");
        expect(result.stderr).toContain("1 faults");
    },
);
