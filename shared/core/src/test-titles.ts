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
const EACH = /\.each\((?:[^;]*?)\)\(\s*(["'`])(test_[^"'`\n]+)\1/g;
const REQUIREMENT = /\b(?:fitness|verifies)\(\s*(["'`])([A-Za-z0-9]+)\1/g;

/** The titles a test file declares, the two titles of a `fitness` or `verifies` included. */
export function titlesOf(text: string): Set<string> {
    const found = new Set<string>();
    for (const match of text.matchAll(LITERAL)) found.add(match[2] ?? "");
    for (const match of text.matchAll(PAIRED))
        found.add(`${match[2] ?? ""}_detects_violation`);
    for (const match of text.matchAll(EACH)) found.add(match[2] ?? "");
    for (const match of text.matchAll(REQUIREMENT)) {
        found.add(testName(match[2] ?? ""));
        found.add(companionName(match[2] ?? ""));
    }
    return found;
}

function* testFiles(directory: string): Generator<string> {
    for (const entry of readdirSync(directory, { withFileTypes: true })) {
        if (skipped.has(entry.name) || entry.name.startsWith("bazel-"))
            continue;
        const path = join(directory, entry.name);
        if (entry.isDirectory()) yield* testFiles(path);
        else if (entry.name.endsWith(".test.ts")) yield path;
    }
}

/** The titles of every `*.test.ts` under `root`. */
export function testTitles(root: string): Set<string> {
    const all = new Set<string>();
    for (const path of testFiles(root))
        for (const title of titlesOf(readFileSync(path, "utf8")))
            all.add(title);
    return all;
}
