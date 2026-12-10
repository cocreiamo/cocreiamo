// The titles of the tests of a tree: what a verification of the model names. A test is written
// `test("<title>", ...)` (or a helper named like `recordsTest`), `variant("<title>", ...)` or `pair("<title>", ...)`; a check of a requirement is
// `fitness(<RequirementName>, ...)` or `verifies(<RequirementName>, ...)`, which stand for the two titles
// `test_<requirement>` and `test_<requirement>_detects_violation` (testing.ts).
import { readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";

import { companionName, testName } from "./requirements.ts";

const skipped = new Set([
    ".git",
    ".cache",
    ".worktrees",
    "node_modules",
    "third_party",
    ".claude",
    ".venv",
]);

const LITERAL =
    /\b(?:[A-Za-z]*[Tt]est|it|variant|pair)\(\s*(["'`])([^"'`\n]+)\1/g;
/** `pair("<title>", ...)` stands for the title and its companion. */
const PAIRED = /\bpair\(\s*(["'`])(test_[^"'`\n]+)\1/g;
/** A table of cases: `test.each(<table>)("<title>", ...)`; the table may span lines. */
const EACH_OPEN = /\.each\(/g;
const EACH_TITLE = /\)\(\s*(["'`])(test_[^"'`\n]+)\1/y;
const REQUIREMENT = /\b(?:fitness|verifies)\(\s*(["'`])([A-Za-z0-9]+)\1/g;

/** The titles a test file declares, the two titles of a `fitness` or `verifies` included. */
export function titlesOf(text: string): Set<string> {
    const found = new Set<string>();
    for (const match of text.matchAll(LITERAL)) found.add(match[2] ?? "");
    for (const match of text.matchAll(PAIRED))
        found.add(`${match[2] ?? ""}_detects_violation`);
    for (const open of text.matchAll(EACH_OPEN)) {
        // Every ")(" before the next ";" may close the table. The table itself is never scanned by a pattern,
        // so there is no backtracking to blow up on input of many ".each(".
        const semicolon = text.indexOf(";", open.index);
        const limit = semicolon < 0 ? text.length : semicolon;
        for (
            let at = text.indexOf(")(", open.index);
            at >= 0 && at < limit;
            at = text.indexOf(")(", at + 1)
        ) {
            EACH_TITLE.lastIndex = at;
            const title = EACH_TITLE.exec(text);
            if (title) found.add(title[2] ?? "");
        }
    }
    for (const match of text.matchAll(REQUIREMENT)) {
        found.add(testName(match[2] ?? ""));
        found.add(companionName(match[2] ?? ""));
    }
    return found;
}

const VITEST_OR_NODE = /\.(?:node-)?test\.ts$/;
const NODE = /\.node-test\.ts$/;

function* testFiles(directory: string, kind: RegExp): Generator<string> {
    for (const entry of readdirSync(directory, { withFileTypes: true })) {
        if (skipped.has(entry.name) || entry.name.startsWith("bazel-"))
            continue;
        const path = join(directory, entry.name);
        if (entry.isDirectory()) yield* testFiles(path, kind);
        else if (kind.test(entry.name)) yield path;
    }
}

function titlesUnder(root: string, kind: RegExp): Set<string> {
    const all = new Set<string>();
    for (const path of testFiles(root, kind))
        for (const title of titlesOf(readFileSync(path, "utf8")))
            all.add(title);
    return all;
}

/** The titles of every `*.test.ts` (Vitest) and `*.node-test.ts` (node:test) under `root`. */
export function testTitles(root: string): Set<string> {
    return titlesUnder(root, VITEST_OR_NODE);
}

/** The titles of the `*.node-test.ts` files under `root`: what `vitest list` does not see. */
export function nodeTestTitles(root: string): Set<string> {
    return titlesUnder(root, NODE);
}
