// Which components a change touches, and what promoting one means. These were the shell tasks
// `components:show` and `components:promote`; the decisions are functions of the output of the build tool,
// and the binaries only run the tools and print.
import {
    existsSync,
    mkdtempSync,
    readFileSync,
    rmSync,
    writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

import { capture } from "../../../core/src/index.ts";

export interface Check {
    readonly folder: string;
    readonly task: string;
}

export interface Shown {
    readonly components: readonly string[];
    readonly checks: readonly Check[];
    /** Present only when the tests were asked for. */
    readonly tests?: string;
}

const lines = (output: string): string[] =>
    output.split("\n").filter((line) => line !== "");

const sorted = (values: Iterable<string>): string[] => [...values].toSorted();

/** The folders of the targets a change affects: `//services/status:test` names `services/status`. */
export function affectedFolders(targets: readonly string[]): string[] {
    const folders = new Set<string>();
    for (const target of targets) {
        const match = /^\/\/([^:]*):/.exec(target);
        if (match?.[1] !== undefined) folders.add(match[1]);
    }
    return sorted(folders);
}

/** The components that are among the affected folders, sorted. */
export function affectedComponents(
    components: readonly string[],
    affected: readonly string[],
): string[] {
    const among = new Set(affected);
    return sorted(components.filter((component) => among.has(component)));
}

/**
 * The query of the test targets a change affects: the tests among its affected targets, and the tests
 * that read the whole tree, which declare no data that names them, so every change runs them. A label is
 * quoted: a name such as `@babel+parser@7.29.17` is not a word of the query language.
 */
export function testsQuery(affectedTargets: readonly string[]): string {
    const quoted = (affectedTargets.length === 0 ? [""] : affectedTargets).map(
        (label) => `"${label}"`,
    );
    return `(tests(//...) intersect set(${quoted.join(" ")} )) union attr(tags, 'tree-wide', tests(//...))`;
}

/** A folder that declares the task `static:check` (shared/) runs only those checks here: its tests are the `whole-tree` job of ci.yml, sharded and run on every change; the others run `check`, which is the whole of it. */
export function checksOf(
    components: readonly string[],
    hasStaticCheck: (folder: string) => boolean,
): Check[] {
    return components.map((folder): Check => ({
        folder,
        task: hasStaticCheck(folder) ? "static:check" : "check",
    }));
}

/** Whether the `mise.toml` of `folder` declares the task `static:check`. */
export function declaresStaticCheck(folder: string): boolean {
    const file = join(folder, "mise.toml");
    if (!existsSync(file)) return false;
    return readFileSync(file, "utf8")
        .split("\n")
        .some((line) => line.startsWith('[tasks."static:check"]'));
}

export interface ShowOptions {
    readonly withTests: boolean;
}

/**
 * The components with a Bazel target that a change affects, between its merge base with `base` and HEAD.
 * A change that cannot be compared (no common ancestor, as in the first push) affects every component.
 * The comparison with the base is made once, here: the jobs that need the components and the ones that
 * need the test targets read it from this one command, and none of them repeats it.
 */
export function showComponents(base: string, options: ShowOptions): Shown {
    const root = capture("git", ["rev-parse", "--show-toplevel"]).trim();
    let components = sorted(
        lines(
            capture("bazelisk", [
                "query",
                'attr(name, "^component$", //...)',
                "--output",
                "package",
            ]),
        ),
    );
    let tests = "//...";
    let merge: string | undefined;
    try {
        merge = capture("git", ["merge-base", base, "HEAD"]).trim();
    } catch {
        merge = undefined;
    }
    if (merge !== undefined) {
        const targets = lines(
            capture("target-determinator", [
                "-bazel",
                "bazelisk",
                "-targets",
                "//...",
                "-delete-cached-worktree",
                merge,
            ]),
        );
        components = affectedComponents(components, affectedFolders(targets));
        if (options.withTests) {
            const folder = mkdtempSync(join(tmpdir(), "components-show-"));
            try {
                const query = join(folder, "query");
                writeFileSync(query, `${testsQuery(targets)}\n`);
                tests = capture("bazelisk", ["query", `--query_file=${query}`])
                    .replace(/\n/g, " ")
                    .replace(/ +$/, "");
            } finally {
                rmSync(folder, { recursive: true, force: true });
            }
            if (tests === "") tests = "none";
        }
    }
    return {
        components,
        // mise starts the task in shared/, and a folder is named from the root.
        checks: checksOf(components, (folder) =>
            declaresStaticCheck(join(root, folder)),
        ),
        ...(options.withTests ? { tests } : {}),
    };
}

/** The lines the task prints, one `name=value` per fact, for a workflow to read. */
export function renderShown(shown: Shown): string[] {
    return [
        `components=${JSON.stringify(shown.components)}`,
        `checks=${JSON.stringify(shown.checks)}`,
        ...(shown.tests === undefined ? [] : [`tests=${shown.tests}`]),
    ];
}

/** What promoting `folder` runs: the packages of the component and of its dependencies, their test targets. */
export function packagesOf(folder: string): string[] {
    return lines(
        capture("bazelisk", [
            "query",
            `attr(name, '^component$', deps(//${folder}:component))`,
            "--output",
            "package",
        ]),
    );
}

export function testsOf(packages: readonly string[]): string[] {
    const targets = packages.map((p) => `//${p}:all`).join(" + ");
    return lines(capture("bazelisk", ["query", `tests(${targets})`]));
}
