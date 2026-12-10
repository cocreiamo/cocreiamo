// Temporary directories and git repositories for the tests that need a tree of their own.
import { commandRunner } from "../../../core/src/process.ts";
import { mkdirSync, mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";

/** A new empty directory. */
export function scratch(): string {
    return mkdtempSync(join(tmpdir(), "shared-tools-"));
}

/** Runs git in `directory` with an identity and without signing, so a test commits anywhere. */
export function git(directory: string, ...args: string[]): void {
    const all = [
        "-C",
        directory,
        "-c",
        "user.name=t",
        "-c",
        "user.email=t@e.test",
        "-c",
        "commit.gpgsign=false",
        "-c",
        "protocol.file.allow=always",
        ...args,
    ];
    const result = commandRunner.run("git", all, { stdio: "pipe" });
    if (result.status !== 0)
        throw new Error(`git ${all.join(" ")} failed: ${result.stderr}`);
}

/** A new empty git repository. */
export function scratchRepo(): string {
    const path = scratch();
    git(path, "init", "-q", "-b", "main");
    return path;
}

/** Writes a file under `root`, creating its folders. */
export function write(root: string, name: string, text = "x"): void {
    const path = join(root, name);
    mkdirSync(dirname(path), { recursive: true });
    writeFileSync(path, text);
}
