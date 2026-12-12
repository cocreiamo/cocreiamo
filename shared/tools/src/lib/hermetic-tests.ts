// Every test runs in the sandbox of Bazel with declared inputs (requirement
// everyTestRunsInTheSandboxWithDeclaredInputs). The check is a function of three inputs: the test files
// of the tree, the texts of its Bazel files and the register of the exceptions (shared/tests/not-hermetic.toml),
// which may only shrink.
import { readdirSync, readFileSync } from "node:fs";
import { join, posix } from "node:path";

import { FileError, parseTomlText } from "../../../core/src/index.ts";

/** The tags of Bazel that take a test out of the sandbox, off the network rule or out of the cache (Bazel, "Common definitions", tags). */
export const ESCAPE_TAGS = [
    "external",
    "local",
    "no-cache",
    "no-remote",
    "no-remote-cache",
    "no-remote-exec",
    "no-sandbox",
    "requires-network",
] as const;

/** The kinds of an exception: a test outside Bazel, a tag that escapes the sandbox, or what the check cannot see (the clock, the network inside a declared test). */
export const KINDS = ["outside", "escape", "unseen"] as const;
export type Kind = (typeof KINDS)[number];

export interface Exception {
    readonly kind: Kind;
    /** The test file, or the Bazel file that carries the tag, from the root of the monorepo. */
    readonly path: string;
    /** The tag, for an exception of kind `escape`. */
    readonly tag?: string;
    readonly reads: string;
    readonly fix: string;
    readonly effort: string;
}

export interface Register {
    /** The number of exceptions; it is lowered with every exception removed and never raised. */
    readonly ceiling: number;
    readonly exceptions: readonly Exception[];
}

export interface Tree {
    /** Every test file, from the root. */
    readonly tests: readonly string[];
    /** The text of every BUILD.bazel and .bzl file, by its path from the root. */
    readonly bazel: ReadonlyMap<string, string>;
}

export interface Input {
    readonly tree: Tree;
    readonly register: Register;
}

const TEST_FILE = /\.(test|spec)\.(ts|mts|js|mjs)$/;
const SKIPPED = new Set([
    ".cache",
    ".git",
    ".worktrees",
    "node_modules",
    "third_party",
]);
// A call of a rule or macro of the monorepo that declares a test of its package.
const TEST_RULE = /\b(\w+_test|node_package|vitest_suite|node_tests)\s*\(/;
const BUILD = "BUILD.bazel";

const withoutComments = (text: string): string =>
    text
        .split("\n")
        .map((line) => line.replace(/(^|\s)#.*$/, ""))
        .join("\n");

/** The package of a file: the nearest folder above it with a BUILD.bazel, or undefined outside every package. */
function packageOf(
    path: string,
    bazel: ReadonlyMap<string, string>,
): string | undefined {
    let folder = posix.dirname(path);
    for (;;) {
        const build = folder === "." ? BUILD : `${folder}/${BUILD}`;
        if (bazel.has(build)) return folder;
        if (folder === ".") return undefined;
        folder = posix.dirname(folder);
    }
}

/** The test files that no Bazel test runs in the sandbox: those of a `tests/tree/` folder, and those of a package that declares no test. */
export function outsideTests(tree: Tree): string[] {
    return tree.tests
        .filter((path) => {
            if (/(^|\/)tests\/tree\//.test(path)) return true;
            const folder = packageOf(path, tree.bazel);
            if (folder === undefined) return true;
            const build = tree.bazel.get(
                folder === "." ? BUILD : `${folder}/${BUILD}`,
            );
            return !TEST_RULE.test(withoutComments(build ?? ""));
        })
        .toSorted();
}

/** Every tag of a Bazel file that escapes the sandbox, as `<path>:<tag>`, and `local = True` as the tag `local`. */
export function escapes(bazel: ReadonlyMap<string, string>): string[] {
    const found = new Set<string>();
    for (const [path, raw] of bazel) {
        const text = withoutComments(raw);
        for (const list of text.matchAll(/\btags\s*=\s*\[([^\]]*)\]/g))
            for (const tag of (list[1] ?? "").matchAll(/"([^"]+)"/g))
                if ((ESCAPE_TAGS as readonly string[]).includes(tag[1] ?? ""))
                    found.add(`${path}:${tag[1]}`);
        if (/\blocal\s*=\s*True\b/.test(text)) found.add(`${path}:local`);
    }
    return [...found].toSorted();
}

const keyOf = (exception: Exception): string =>
    exception.kind === "escape"
        ? `${exception.path}:${exception.tag ?? ""}`
        : exception.path;

/** Every violation of the requirement: a test outside the sandbox or an escaping tag that the register does not hold, an entry that no longer holds, and a register that grew. */
export function hermeticFaults(input: Input): string[] {
    const { tree, register } = input;
    const faults: string[] = [];
    const listed = new Map<string, Exception>();
    for (const exception of register.exceptions) {
        const key = keyOf(exception);
        if (listed.has(key))
            faults.push(`${key}: listed twice in the register`);
        listed.set(key, exception);
    }
    const outside = new Set(outsideTests(tree));
    const escaping = new Set(escapes(tree.bazel));
    const known = new Set(tree.tests);
    for (const path of outside)
        if (listed.get(path)?.kind !== "outside")
            faults.push(
                `${path}: runs outside the sandbox of Bazel; declare what it reads and run it in a Bazel test (tests/repository/ for one that reads the whole tree), the register of exceptions may not grow`,
            );
    for (const key of escaping)
        if (listed.get(key)?.kind !== "escape")
            faults.push(
                `${key}: the tag takes a test out of the sandbox; declare what the test needs instead, the register of exceptions may not grow`,
            );
    for (const [key, exception] of listed) {
        const holds =
            exception.kind === "outside"
                ? outside.has(key)
                : exception.kind === "escape"
                  ? escaping.has(key)
                  : known.has(key);
        if (!holds)
            faults.push(
                `${key}: the register lists an exception of kind ${exception.kind} that no longer holds; remove it and lower the ceiling`,
            );
    }
    const count = register.exceptions.length;
    if (count > register.ceiling)
        faults.push(
            `the register holds ${count} exceptions, above its ceiling of ${register.ceiling}: it may only shrink`,
        );
    if (count < register.ceiling)
        faults.push(
            `the register holds ${count} exceptions: lower its ceiling from ${register.ceiling} to ${count}`,
        );
    return faults;
}

const FIELDS = ["kind", "path", "reads", "fix", "effort"] as const;

/** Reads the register, failing with the file and the field. */
export function parseRegister(file: string, text: string): Register {
    const raw = parseTomlText(file, text) as Record<string, unknown>;
    const ceiling = raw["ceiling"];
    if (
        typeof ceiling !== "number" ||
        !Number.isInteger(ceiling) ||
        ceiling < 0
    )
        throw new FileError(file, "ceiling", "must be a whole number");
    const entries = raw["exception"] ?? [];
    if (!Array.isArray(entries))
        throw new FileError(file, "exception", "must be a list of tables");
    const exceptions = entries.map((entry: unknown, index): Exception => {
        const field = `exception[${index}]`;
        if (entry === null || typeof entry !== "object")
            throw new FileError(file, field, "must be a table");
        const table = entry as Record<string, unknown>;
        for (const name of FIELDS)
            if (typeof table[name] !== "string" || table[name] === "")
                throw new FileError(file, `${field}.${name}`, "must be a text");
        const kind = table["kind"] as string;
        if (!(KINDS as readonly string[]).includes(kind))
            throw new FileError(
                file,
                `${field}.kind`,
                `must be one of ${KINDS.join(", ")}`,
            );
        const tag = table["tag"];
        if ((kind === "escape") !== (typeof tag === "string"))
            throw new FileError(
                file,
                `${field}.tag`,
                "is given for an exception of kind escape, and only for it",
            );
        return {
            kind: kind as Kind,
            path: table["path"] as string,
            ...(typeof tag === "string" ? { tag } : {}),
            reads: table["reads"] as string,
            fix: table["fix"] as string,
            effort: table["effort"] as string,
        };
    });
    return { ceiling, exceptions };
}

/** The test files and the Bazel files under `root`, as the sandbox shows them (a declared file may be a symbolic link). */
export function readTree(root: string): Tree {
    const tests: string[] = [];
    const bazel = new Map<string, string>();
    const walk = (folder: string, prefix: string): void => {
        for (const entry of readdirSync(folder, { withFileTypes: true })) {
            // The output folders of Bazel (bazel-bin, bazel-out), not a file named after it.
            if (SKIPPED.has(entry.name) || /^bazel-[^.]+$/.test(entry.name))
                continue;
            const path = join(folder, entry.name);
            const relative =
                prefix === "" ? entry.name : `${prefix}/${entry.name}`;
            if (entry.isDirectory()) walk(path, relative);
            else if (TEST_FILE.test(entry.name)) tests.push(relative);
            else if (entry.name === BUILD || entry.name.endsWith(".bzl"))
                bazel.set(relative, readFileSync(path, "utf8"));
        }
    };
    walk(root, "");
    return { tests: tests.toSorted(), bazel };
}
