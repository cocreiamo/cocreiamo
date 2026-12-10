// The requirements of the SysML models, as TypeScript names. The link between a requirement and its
// test is written once: the name of the requirement. A test of a check is declared with
// `fitness(<RequirementName>, ...)` (testing.ts), which derives the names `test_<requirement in
// snake case>` and `test_<...>_detects_violation` that the model's `verification def` states, so the
// requirement, its test and its companion cannot be spelled differently. The list of names is
// generated from the models by `mise run generate`; a name that is not a requirement does not compile.
import { readdirSync, readFileSync } from "node:fs";
import { join, relative } from "node:path";

const skipped = new Set([
    ".git",
    ".cache",
    ".worktrees",
    "node_modules",
    "third_party",
    ".claude",
    ".venv",
]);

function* walk(directory: string): Generator<string> {
    for (const entry of readdirSync(directory, { withFileTypes: true })) {
        if (skipped.has(entry.name) || entry.name.startsWith("bazel-"))
            continue;
        const path = join(directory, entry.name);
        if (entry.isDirectory()) yield* walk(path);
        else if (entry.name.endsWith(".sysml")) yield path;
    }
}

/** The requirement usages (`requirement <name> {`) of every model under `root`, with the file that declares each; definitions (`requirement def`) are not requirements of the product. */
export function requirementsOf(root: string): { name: string; file: string }[] {
    const found: { name: string; file: string }[] = [];
    for (const path of walk(root)) {
        for (const match of readFileSync(path, "utf8").matchAll(
            /^\s*requirement\s+(?:<[^>]*>\s*)?(?!def\b)([A-Za-z][A-Za-z0-9]*)\s*[{:]/gm,
        )) {
            found.push({ name: match[1] ?? "", file: relative(root, path) });
        }
    }
    return found.toSorted(
        (a, b) => a.name.localeCompare(b.name) || a.file.localeCompare(b.file),
    );
}

/** `aBranchIsAdopted` to `a_branch_is_adopted`: the form a verification and a test are named in. */
export function snake(requirement: string): string {
    return requirement
        .replace(/([a-z0-9])([A-Z])/g, "$1_$2")
        .replace(/([A-Z])([A-Z][a-z])/g, "$1_$2")
        .toLowerCase();
}

/** The name of the test that verifies a requirement, and of its companion. */
export function testName(requirement: string): string {
    return `test_${snake(requirement)}`;
}

export function companionName(requirement: string): string {
    return `${testName(requirement)}_detects_violation`;
}
