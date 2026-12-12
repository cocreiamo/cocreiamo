// The tracked text of a repository, read once: the files `git ls-files` lists, as text. A symbolic link and a
// file that is not UTF-8 are not text.
import {
    existsSync,
    globSync,
    lstatSync,
    readFileSync,
    statSync,
} from "node:fs";
import { basename, join, sep } from "node:path";

import { capture } from "../../../core/src/exec.ts";

export interface TextFile {
    readonly name: string;
    readonly text: string;
}

/** The names `git ls-files -z` lists under `root`, limited by `pathspecs`. */
export function trackedNames(
    root: string,
    pathspecs: readonly string[] = [],
): string[] {
    const args = [
        "ls-files",
        "-z",
        ...(pathspecs.length > 0 ? ["--", ...pathspecs] : []),
    ];
    return capture("git", args, { cwd: root })
        .split("\0")
        .filter((name) => name !== "");
}

/** The text of `name` under `root`, or undefined when it is not a regular file of UTF-8 text. */
export function readText(root: string, name: string): string | undefined {
    const path = join(root, name);
    try {
        const status = lstatSync(path);
        if (!status.isFile()) return undefined;
        return new TextDecoder("utf-8", { fatal: true }).decode(
            readFileSync(path),
        );
    } catch {
        return undefined;
    }
}

export function trackedText(
    root: string,
    pathspecs: readonly string[] = [],
    skip: (name: string) => boolean = () => false,
): TextFile[] {
    const files: TextFile[] = [];
    for (const name of trackedNames(root, pathspecs)) {
        if (skip(name)) continue;
        const text = readText(root, name);
        if (text !== undefined) files.push({ name, text });
    }
    return files;
}

// What a test of tests/repository/ may read: the files the sandbox shows, declared as TREE in
// shared/bazel/node.bzl (requirement everyTestRunsInTheSandboxWithDeclaredInputs). Outside the sandbox the same
// folders are skipped that TREE leaves out, and a nested checkout (a folder with its own .git) is not walked.
const UNDECLARED = new Set([
    ".cache",
    ".git",
    ".worktrees",
    "node_modules",
    "third_party",
]);

function undeclared(root: string, path: string): boolean {
    const name = basename(path);
    if (UNDECLARED.has(name) || /^bazel-[^.]+$/.test(name)) return true;
    return path !== "." && existsSync(join(root, path, ".git"));
}

function isFile(path: string): boolean {
    try {
        return statSync(path).isFile();
    } catch {
        return false;
    }
}

/** The names under `root` that match `patterns`, read from the files themselves and not from git. */
export function declaredNames(
    root: string,
    patterns: readonly string[],
): string[] {
    return globSync([...patterns], {
        cwd: root,
        exclude: (path: string) => undeclared(root, path),
    })
        .filter((name) => isFile(join(root, name)))
        .map((name) => name.split(sep).join("/"))
        .toSorted();
}

/** The text of the names `declaredNames` lists; a file is read through a symbolic link, as the sandbox shows it. */
export function declaredText(
    root: string,
    patterns: readonly string[],
    skip: (name: string) => boolean = () => false,
): TextFile[] {
    const files: TextFile[] = [];
    for (const name of declaredNames(root, patterns)) {
        if (skip(name)) continue;
        try {
            files.push({
                name,
                text: new TextDecoder("utf-8", { fatal: true }).decode(
                    readFileSync(join(root, name)),
                ),
            });
        } catch {
            continue;
        }
    }
    return files;
}
