// The tracked text of a repository, read once: the files `git ls-files` lists, as text. A symbolic link and a
// file that is not UTF-8 are not text.
import { lstatSync, readFileSync } from "node:fs";
import { join } from "node:path";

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
