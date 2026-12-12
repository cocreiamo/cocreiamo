// What components:show leaves to the tree: that no folder of third_party is a component, and that the
// tests that read the whole tree are in the query of every change.
import {
    existsSync,
    mkdirSync,
    readdirSync,
    readFileSync,
    rmSync,
    statSync,
} from "node:fs";
import { join, resolve } from "node:path";
import { afterEach, expect, test } from "vitest";

import { miseTasks } from "../../../core/src/index.ts";
import { testsQuery } from "../../src/lib/components.ts";
import { scratch } from "../helpers/scratch-repo.ts";

const SHARED = resolve(import.meta.dirname, "..", "..", "..");
const MONOREPO = resolve(SHARED, "..");
const made: string[] = [];
afterEach(() => {
    for (const path of made.splice(0))
        rmSync(path, { recursive: true, force: true });
});

/** Why a change under third_party could name a component: the build tool reads the folder, or a fork has no METADATA.toml that says what it is. */
function thirdPartyFaults(
    ignored: string,
    folders: readonly string[],
): string[] {
    const faults = ignored.split(/\s+/).includes("third_party")
        ? []
        : ["the build tool reads third_party"];
    return [
        ...faults,
        ...folders
            .filter((folder) => !existsSync(join(folder, "METADATA.toml")))
            .map(
                (folder) =>
                    `${folder.split("/").at(-1) ?? folder} has no METADATA.toml`,
            ),
    ];
}

test("test_third_party_changes_touch_no_folder", () => {
    const directory = join(MONOREPO, "third_party");
    const folders = readdirSync(directory)
        .map((name) => join(directory, name))
        .filter((path) => statSync(path).isDirectory());
    expect(folders.length).toBeGreaterThan(0);
    expect(
        thirdPartyFaults(
            readFileSync(join(MONOREPO, ".bazelignore"), "utf8"),
            folders,
        ),
    ).toEqual([]);
});

test("test_third_party_changes_touch_no_folder_detects_violation", () => {
    const tmp = scratch();
    made.push(tmp);
    const ignored = readFileSync(join(MONOREPO, ".bazelignore"), "utf8");
    expect(
        thirdPartyFaults(ignored.replaceAll("third_party", ""), []),
    ).not.toEqual([]);
    mkdirSync(join(tmp, "fork"));
    expect(thirdPartyFaults(ignored, [join(tmp, "fork")])).not.toEqual([]);
});

/** Why a test that reads the whole tree could be left out of a change's tests: the tests of `tests/tree/` are no Bazel target, `typed:test` of the root mise.toml runs them, so the check names the workspace that holds them. */
function treeWideFaults(query: string, buildText: string): string[] {
    return [
        ...(query.includes("tree-wide")
            ? []
            : ["the query leaves out the tree-wide tests"]),
        ...(buildText.includes("--workspace shared/tools")
            ? []
            : ["shared/ tags no tree-wide test"]),
    ];
}

test("test_the_tests_that_read_the_whole_tree_run_for_every_change", () => {
    expect(
        treeWideFaults(
            testsQuery(["//www:site"]),
            JSON.stringify(miseTasks(MONOREPO)["typed:test"] ?? {}),
        ),
    ).toEqual([]);
});

test("test_the_tests_that_read_the_whole_tree_run_for_every_change_detects_violation", () => {
    expect(treeWideFaults("tests(//...) intersect set()", "")).toEqual([
        "the query leaves out the tree-wide tests",
        "shared/ tags no tree-wide test",
    ]);
});
