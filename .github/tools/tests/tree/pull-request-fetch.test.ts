// The task that brings the open pull request's files into the tree: run as the line of mise.toml reads, against a throwaway remote.
import { execFileSync } from "../../../../shared/core/src/process.ts";
import { mkdtempSync, readFileSync, writeFileSync, mkdirSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";

import { describe, expect, test } from "vitest";

const line = (() => {
    const text = readFileSync(
        resolve(import.meta.dirname, "../../../../mise.toml"),
        "utf8",
    );
    const at = text.indexOf('[tasks."pull-request:fetch"]');
    const match = /^run = '(.*)'$/m.exec(text.slice(at)) ?? [];
    return match[1] ?? "";
})();

function git(cwd: string, ...args: string[]): void {
    execFileSync("git", args, { cwd, stdio: "ignore" });
}

function remote(): { origin: string; work: string } {
    const root = mkdtempSync(join(tmpdir(), "fetch-"));
    const origin = join(root, "origin.git");
    const work = join(root, "work");
    mkdirSync(work);
    git(root, "init", "--bare", "-b", "main", origin);
    git(work, "init", "-b", "main");
    git(work, "config", "user.email", "t@example.org");
    git(work, "config", "user.name", "t");
    git(work, "config", "commit.gpgsign", "false");
    git(work, "remote", "add", "origin", origin);
    mkdirSync(join(work, "work"));
    writeFileSync(join(work, "work", "a.md"), "main\n");
    git(work, "add", "-A");
    git(work, "commit", "-m", "main");
    git(work, "push", "origin", "main");
    return { origin, work };
}

const task = (cwd: string, branch: string): void => {
    execFileSync("sh", ["-c", line], {
        cwd,
        stdio: "ignore",
        env: { ...process.env, BRANCH: branch, TAKE: "work" },
    });
};

describe("the files of the open pull request", () => {
    test("are brought into the tree from its fixed branch", () => {
        expect(line).toContain("git fetch");
        const { work } = remote();
        git(work, "checkout", "-b", "due/scan");
        writeFileSync(join(work, "work", "b.md"), "from the pull request\n");
        git(work, "add", "-A");
        git(work, "commit", "-m", "record");
        git(work, "push", "origin", "due/scan");
        git(work, "checkout", "main");
        task(work, "due/scan");
        expect(readFileSync(join(work, "work", "b.md"), "utf8")).toBe(
            "from the pull request\n",
        );
    });

    test("leave the tree as it is when there is no branch (the companion)", () => {
        const { work } = remote();
        task(work, "due/scan");
        expect(() => readFileSync(join(work, "work", "b.md"))).toThrow();
        expect(readFileSync(join(work, "work", "a.md"), "utf8")).toBe("main\n");
    });
});
