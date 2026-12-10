// Temporary directories and git repositories for the tests that need a tree of their own.
import { execFileSync } from "../../../core/src/process.ts";
import { mkdirSync, mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";

/** A new empty directory. */
export function scratch(): string {
    return mkdtempSync(join(tmpdir(), "shared-tools-"));
}

/** Runs git in `directory` with an identity and without signing, so a test commits anywhere. */
export function git(directory: string, ...args: string[]): void {
    execFileSync(
        "git",
        [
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
        ],
        { stdio: "pipe" },
    );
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
