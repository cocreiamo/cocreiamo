// The Bazel files agree with the npm packages: every package.json has its BUILD.bazel with its test,
// every label of a BUILD.bazel resolves, and every package.json is read by the translation of the lock.
import { readFileSync } from "node:fs";
import { join, resolve } from "node:path";
import { expect, test } from "vitest";

import { capture } from "../../../core/src/index.ts";
import {
    labelFaults,
    parentOf,
    testFaults,
    translationFaults,
    workspaceFolders,
} from "../../src/lib/bazel-consistency.ts";

const ROOT = resolve(import.meta.dirname, "../../../..");
const tracked = (...patterns: string[]): string[] =>
    capture("git", ["ls-files", "-z", "--", ...patterns], { cwd: ROOT })
        .split("\0")
        .filter((path) => path !== "" && !path.startsWith("third_party/"));
const read = (path: string): string => readFileSync(join(ROOT, path), "utf8");
const buildOf = (folder: string): string | undefined => {
    try {
        return read(join(folder, "BUILD.bazel"));
    } catch {
        return undefined;
    }
};

const FOLDERS = workspaceFolders(read("pnpm-workspace.yaml"));

test("every workspace package has a BUILD.bazel with its test", () => {
    expect(FOLDERS.length).toBeGreaterThan(0);
    expect(FOLDERS.flatMap((f) => testFaults(f, buildOf(f)))).toEqual([]);
});

test("every folder with a package.json is a workspace package or a vendored one", () => {
    const stray = tracked("*package.json")
        .map(parentOf)
        .filter(
            (folder) =>
                folder !== "" &&
                !FOLDERS.includes(folder) &&
                !folder.startsWith(".mise/") &&
                folder !== ".clusterfuzzlite",
        );
    expect(stray).toEqual([]);
});

test("every label of a BUILD.bazel resolves", () => {
    const builds = tracked("*BUILD.bazel").filter(
        (path) => path === "BUILD.bazel" || path.endsWith("/BUILD.bazel"),
    );
    expect(builds.length).toBeGreaterThan(5);
    expect(
        builds.flatMap((path) => labelFaults(ROOT, parentOf(path), read(path))),
    ).toEqual([]);
});

test("every package.json of the workspace is read by the translation of the lock", () => {
    expect(translationFaults(FOLDERS, read("MODULE.bazel"))).toEqual([]);
});

test("the consistency rules detect a violation", () => {
    expect(testFaults("a", undefined)).toHaveLength(1);
    expect(testFaults("a", 'load("x", "y")\n')).toHaveLength(1);
    expect(
        testFaults(
            "a",
            'node_package(name = "node_modules", vitest_test = v)\n',
        ),
    ).toEqual([]);
    expect(
        labelFaults(
            ROOT,
            "shared/core",
            'x = ["//shared/core:no_such_target"]',
        ),
    ).toHaveLength(1);
    expect(
        labelFaults(
            ROOT,
            "shared/core",
            'x = [":sources", "//shared:schemas"]',
        ),
    ).toEqual([]);
    expect(
        labelFaults(ROOT, "shared/core", 'x = ["//nowhere:t"]'),
    ).toHaveLength(1);
    expect(labelFaults(ROOT, "shared/core", '# "//nowhere:t"\n')).toEqual([]);
    // A link of the npm store, which Gazelle names in the deps of a ts_project, resolves where the package links them.
    expect(
        labelFaults(ROOT, "shared/core", 'x = [":node_modules/vitest"]'),
    ).toEqual([]);
    expect(
        labelFaults(ROOT, "shared/bazel", 'x = [":node_modules/vitest"]'),
    ).toHaveLength(1);
    expect(
        testFaults("a", 'node_package(name = "node_modules")\n'),
    ).toHaveLength(1);
    expect(
        labelFaults(
            ROOT,
            "shared/core",
            'x = [":node_modules/ajv", "//releases:__subpackages__", "//shared/core:__pkg__"]',
        ),
    ).toEqual([]);
    expect(
        labelFaults(ROOT, "shared/core", 'x = [":node_modules/no-such-dep"]'),
    ).toHaveLength(1);
    expect(
        labelFaults(ROOT, "shared/core", 'x = ["//nowhere:__subpackages__"]'),
    ).toHaveLength(1);
    expect(
        labelFaults(ROOT, "shared/core", 'x = [":no_such_target/ajv"]'),
    ).toHaveLength(1);
    expect(
        translationFaults(
            ["a", "b"],
            'npm.npm_translate_lock(\n    data = ["//a:package.json"],\n)\n',
        ),
    ).toEqual([
        "MODULE.bazel: npm_translate_lock data does not list //b:package.json",
    ]);
});
