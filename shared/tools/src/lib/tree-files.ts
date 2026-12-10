// The files of a repository that its checks read: the ones git tracks and the ones it does not
// ignore. A generated or third-party tree that the repository ignores (a build output, a cache, a
// dependency folder) is not the repository's own, so no check reads it. The pointer `shared/` and
// the vendored `third_party/` are left out as well, and a submodule is not entered: its files
// belong to another repository.
import { readFileSync, statSync } from "node:fs";
import { join } from "node:path";

import { capture } from "../../../core/src/index.ts";

/** The folders that are not the repository's own, at any depth. */
export const NOT_OWN: readonly string[] = ["shared", "third_party"];

/** The order of `PurePosixPath`: part by part, so `a/b` sorts before `a-b`. */
export function comparePaths(left: string, right: string): number {
    const a = left.split("/");
    const b = right.split("/");
    for (let i = 0; i < Math.min(a.length, b.length); i++) {
        const x = a[i] ?? "";
        const y = b[i] ?? "";
        if (x !== y) return x < y ? -1 : 1;
    }
    return a.length - b.length;
}

function isFile(path: string): boolean {
    try {
        return statSync(path).isFile();
    } catch {
        return false;
    }
}

/**
 * Sorted relative paths (with `/`) of the files of `root` that git tracks or does not ignore,
 * without `shared/` and `third_party/` at any depth and without submodules. A tracked file that is
 * deleted in the working tree is left out. Fails when `root` is not in a git repository.
 */
export function repositoryFiles(root: string): string[] {
    let listing: string;
    try {
        listing = capture(
            "git",
            [
                "-C",
                root,
                "ls-files",
                "-z",
                "--cached",
                "--others",
                "--exclude-standard",
            ],
            { cwd: process.cwd() },
        );
    } catch (error) {
        throw new Error(
            `${root}: git cannot list the files: ${(error as Error).message.trim()}`,
            { cause: error },
        );
    }
    const found = new Set<string>();
    for (const name of listing.split("\0")) {
        if (name === "") continue;
        if (name.split("/").some((part) => NOT_OWN.includes(part))) continue;
        // A submodule is listed as one entry that is a directory, not a file.
        if (isFile(join(root, name))) found.add(name);
    }
    return [...found].toSorted(comparePaths);
}

/** The text of a file, or null when it cannot be read or is not UTF-8 (a binary file). */
export function readTextOrNull(path: string): string | null {
    try {
        return new TextDecoder("utf-8", { fatal: true }).decode(
            readFileSync(path),
        );
    } catch {
        return null;
    }
}

function segmentPattern(segment: string): string {
    let out = "";
    for (let i = 0; i < segment.length; i++) {
        const c = segment.charAt(i);
        if (c === "*") out += "[^/]*";
        else if (c === "?") out += "[^/]";
        else if (c === "[") {
            const end = segment.indexOf("]", i + 2);
            if (end === -1) out += "\\[";
            else {
                const body = segment.slice(i + 1, end);
                out += body.startsWith("!")
                    ? `[^${body.slice(1)}]`
                    : `[${body}]`;
                i = end;
            }
        } else out += c.replace(/[.+^${}()|\\/\]]/g, "\\$&");
    }
    return out;
}

const compiled = new Map<string, RegExp>();

/**
 * Whether `path` matches the whole of `pattern`, the way `PurePosixPath.full_match` reads it: `*`
 * stays inside a segment, a segment `**` is any number of segments (none included).
 */
export function fullMatch(path: string, pattern: string): boolean {
    let regexp = compiled.get(pattern);
    if (regexp === undefined) {
        const segments = pattern.split("/");
        let source = "^";
        segments.forEach((segment, index) => {
            const last = index === segments.length - 1;
            if (segment === "**") source += last ? ".*" : "(?:[^/]+/)*";
            else source += segmentPattern(segment) + (last ? "" : "/");
        });
        regexp = new RegExp(`${source}$`, "s");
        compiled.set(pattern, regexp);
    }
    return regexp.test(path);
}

/** The name of the last segment of a path. */
export function baseName(path: string): string {
    return path.slice(path.lastIndexOf("/") + 1);
}

/** The extension of the last segment, with its dot, or "" (the `suffix` of a `PurePosixPath`). */
export function suffixOf(path: string): string {
    const name = baseName(path);
    const dot = name.lastIndexOf(".");
    return dot <= 0 || dot === name.length - 1 ? "" : name.slice(dot);
}
