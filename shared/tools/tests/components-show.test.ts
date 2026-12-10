// The task that names the components a change touches, run with stand-ins for the build tool and the
// tool that compares two revisions, in a real git repository.
import { mkdirSync, readFileSync, rmSync } from "node:fs";
import { join, resolve } from "node:path";
import { afterEach, describe, expect, test } from "vitest";

import {
    checksOf,
    affectedFolders,
    testsQuery,
} from "../src/lib/components.ts";
import { git, scratch, write } from "./helpers/scratch-repo.ts";
import { StandIns, type Run } from "./helpers/standins.ts";

const BIN = resolve(
    import.meta.dirname,
    "..",
    "src",
    "bin",
    "components-show.ts",
);
const COMPONENTS = "www\\nservices/status\\nservices/sites\\n";
const made: string[] = [];
afterEach(() => {
    for (const path of made.splice(0))
        rmSync(path, { recursive: true, force: true });
});

function temporary(): string {
    const path = scratch();
    made.push(path);
    return path;
}

function repository(directory: string, history = true): string {
    const repo = join(directory, "repo");
    mkdirSync(repo);
    git(repo, "init", "-q", "-b", "main");
    write(repo, "a", "1");
    git(repo, "add", "a");
    git(repo, "commit", "-q", "-m", "first");
    if (history) {
        git(repo, "branch", "base");
    } else {
        git(repo, "checkout", "-q", "--orphan", "base");
        git(repo, "commit", "-q", "--allow-empty", "-m", "unrelated");
        git(repo, "checkout", "-q", "main");
    }
    write(repo, "a", "2");
    git(repo, "commit", "-q", "-am", "second");
    return repo;
}

function show(
    directory: string,
    affected: string,
    options: { history?: boolean; tests?: boolean; testTargets?: string } = {},
): { result: Run; stand: StandIns } {
    const stand = new StandIns(join(directory, "fake"));
    stand.add(
        "bazelisk",
        `case "$*" in *query_file*) cp "\${2#--query_file=}" "${directory}/query"; printf '${options.testTargets ?? "//www:t\\n//services/status:t\\n"}';; *) printf '${COMPONENTS}';; esac`,
    );
    stand.add("target-determinator", `printf '${affected}'`);
    const result = stand.run(
        [
            process.execPath,
            BIN,
            "base",
            ...(options.tests === true ? ["--tests"] : []),
        ],
        { cwd: repository(directory, options.history ?? true) },
    );
    return { result, stand };
}

const first = (run: Run): string => run.stdout.trim().split("\n")[0] ?? "";
const last = (run: Run): string => run.stdout.trim().split("\n").at(-1) ?? "";
const checksLine = (run: Run): string =>
    run.stdout.split("\n").find((line) => line.startsWith("checks=")) ?? "";

describe("components:show", () => {
    test("test_a_change_touches_only_the_folders_it_lies_in", () => {
        const { result } = show(
            temporary(),
            "//services/status:test\\n//services/status:lint\\n//shared/bazel:x\\n",
        );
        expect(result.status, result.stderr).toBe(0);
        expect(first(result)).toBe('components=["services/status"]');
        expect(checksLine(result)).toBe(
            'checks=[{"folder":"services/status","task":"check"}]',
        );
    });

    test("test_a_change_touches_only_the_folders_it_lies_in_detects_violation", () => {
        const directory = temporary();
        const { result } = show(
            directory,
            "//www:site\\n//services/sites:test\\n",
        );
        expect(first(result)).toBe('components=["services/sites","www"]');
        expect(result.stdout).not.toContain("services/status");
        // A folder that declares `static:check` runs only those checks here: its tests are the sharded `whole-tree` job.
        const other = temporary();
        const stand = new StandIns(join(other, "split"));
        stand.add("bazelisk", "printf 'www\\n'");
        stand.add("target-determinator", "printf '//www:site\\n'");
        const root = repository(other);
        write(root, "www/mise.toml", '[tasks."static:check"]\nrun = "true"\n');
        const split = stand.run([process.execPath, BIN, "base"], { cwd: root });
        expect(checksLine(split)).toBe(
            'checks=[{"folder":"www","task":"static:check"}]',
        );
        // The task runs in its own folder, as mise starts it: the folders are read from the root all the same.
        const inside = stand.run([process.execPath, BIN, "base"], {
            cwd: join(root, "www"),
        });
        expect(checksLine(inside)).toBe(
            'checks=[{"folder":"www","task":"static:check"}]',
        );
    });

    test("test_a_change_that_cannot_be_compared_touches_every_component", () => {
        const { result, stand } = show(temporary(), "//www:site\\n", {
            history: false,
        });
        expect(result.status, result.stderr).toBe(0);
        expect(first(result)).toBe(
            'components=["services/sites","services/status","www"]',
        );
        expect(stand.calls("target-determinator")).toEqual([]);
    });

    test("test_a_change_that_cannot_be_compared_touches_every_component_detects_violation", () => {
        const { result } = show(temporary(), "//www:site\\n", {
            history: true,
        });
        expect(first(result)).toBe('components=["www"]');
    });

    test("test_the_comparison_is_made_once_for_components_and_tests", () => {
        const directory = temporary();
        const label =
            "//:.aspect_rules_js/node_modules/@babel+parser@7.29.17/dir";
        const { result, stand } = show(
            directory,
            `//www:site\\n//services/status:test\\n${label}\\n`,
            { tests: true },
        );
        expect(result.status, result.stderr).toBe(0);
        // A name with a plus is no word of the query language: each label is quoted.
        const query = readFileSync(join(directory, "query"), "utf8");
        expect(query).toContain(`"${label}"`);
        expect(
            query,
            "the tests that read the whole tree run for every change",
        ).toContain("tree-wide");
        const lines = result.stdout.trim().split("\n");
        expect(lines[0]).toBe('components=["services/status","www"]');
        expect(lines.at(-1)).toBe("tests=//www:t //services/status:t");
        expect(stand.calls("target-determinator")).toHaveLength(1);
    });

    test("test_the_comparison_is_made_once_for_components_and_tests_detects_violation", () => {
        // No test affected: the word the next job reads as "nothing to test"; no comparison: every test.
        const none = show(temporary(), "//www:site\\n", {
            tests: true,
            testTargets: "",
        });
        expect(last(none.result)).toBe("tests=none");
        const every = show(temporary(), "//www:site\\n", {
            tests: true,
            history: false,
        });
        expect(last(every.result)).toBe("tests=//...");
        expect(every.stand.calls("target-determinator")).toEqual([]);
    });
});

describe("the parts of components:show that are functions", () => {
    test("the folder of a target is what lies before its colon", () => {
        expect(
            affectedFolders(["//a/b:c", "//a/b:d", "//:root", "@x//y:z"]),
        ).toEqual(["", "a/b"]);
    });

    test("a folder that declares static:check runs only those checks among the folders", () => {
        expect(checksOf(["a", "b"], (folder) => folder === "a")).toEqual([
            { folder: "a", task: "static:check" },
            { folder: "b", task: "check" },
        ]);
    });

    test("the query keeps the tests that read the whole tree", () => {
        expect(testsQuery(["//a:t"])).toContain(
            "attr(tags, 'tree-wide', tests(//...))",
        );
    });
});
