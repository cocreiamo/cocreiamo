// components:promote: the green ref of a component advances only on its own pass.
//
// The command runs against stand-ins for `bazelisk` and `mise`, and the real git on a clone of a
// local origin: a red test or a red check must leave the green ref of the origin untouched.
import { spawnSync } from "../../core/src/process.ts";
import { rmSync } from "node:fs";
import { join, resolve } from "node:path";
import { afterEach, beforeEach, describe, expect, test } from "vitest";

import { git, scratch } from "./helpers/scratch-repo.ts";
import { StandIns } from "./helpers/standins.ts";

const PROMOTE = resolve(
    import.meta.dirname,
    "..",
    "src",
    "bin",
    "components-promote.ts",
);
const PACKAGES = "services/status\nshared";

let directory = "";
let work = "";
let origin = "";
let tools: StandIns;

/** The commit a ref names in a repository, or "" when there is none. */
function commitOf(repository: string, ref: string): string {
    const result = spawnSync(
        "git",
        ["-C", repository, "rev-parse", "--verify", "-q", ref],
        {
            encoding: "utf8",
        },
    );
    return result.status === 0 ? result.stdout.trim() : "";
}

const GREEN = "refs/heads/green/services/status";
const green = () => commitOf(origin, GREEN);
const head = () => commitOf(work, "HEAD");

beforeEach(() => {
    directory = scratch();
    tools = new StandIns(directory);
    tools.add(
        "bazelisk",
        `case "$*" in
  query\\ attr*) cat "$FAKE_DIR/packages";;
  query\\ tests*) cat "$FAKE_DIR/tests" 2>/dev/null;;
  test*) [ ! -f "$FAKE_DIR/red_test" ];;
esac`,
    );
    tools.add(
        "mise",
        'grep -qxF "$2" "$FAKE_DIR/red_checks" 2>/dev/null && exit 1; exit 0',
    );
    origin = join(directory, "origin");
    work = join(directory, "work");
    git(directory, "init", "-q", "--bare", "-b", "main", origin);
    git(directory, "clone", "-q", origin, work);
    git(work, "commit", "-q", "--allow-empty", "-m", "first");
    git(work, "push", "-q", "origin", "HEAD:main");
    tools.file("packages", `${PACKAGES}\n`);
    tools.file("tests", "//shared:test_a\n//services/status:test_b\n");
});
afterEach(() => {
    rmSync(directory, { recursive: true, force: true });
});

function promote(folder = "services/status") {
    return tools.run([process.execPath, PROMOTE, folder], {
        cwd: work,
        env: { GH_TOKEN: "t" },
    });
}

describe("component green advances only on its own pass", () => {
    test("test_component_green_advances_only_on_its_own_pass", () => {
        const result = promote();
        expect(result.status, result.stderr).toBe(0);
        // Every package the component depends on is tested and checked, the tests as one call.
        expect(tools.calls("bazelisk").at(-1)).toBe(
            "test //shared:test_a //services/status:test_b",
        );
        expect(tools.calls("mise")).toEqual([
            "run //services/status:check",
            "run //shared:check",
        ]);
        expect(result.stdout).toContain(`green/services/status -> ${head()}`);
        expect(green()).toBe(head());
    });

    test("test_component_green_advances_only_on_its_own_pass_detects_violation", () => {
        // A red test of any package of the component leaves the ref where it was.
        tools.file("red_test");
        const result = promote();
        expect(result.status).not.toBe(0);
        expect(green()).toBe("");
        expect(tools.calls("mise"), "no check runs after a red test").toEqual(
            [],
        );
    });

    test("test_component_green_advances_only_on_its_own_pass_red_check", () => {
        tools.file("red_checks", "//shared:check\n");
        const result = promote();
        expect(result.status).not.toBe(0);
        expect(green()).toBe("");
    });

    test("test_component_green_advances_only_on_its_own_pass_no_test", () => {
        tools.file("tests", "");
        const result = promote();
        expect(result.status, result.stderr).toBe(0);
        expect(
            tools.calls("bazelisk").filter((call) => call.startsWith("test")),
        ).toEqual([]);
        expect(tools.calls("mise")).toHaveLength(2);
    });

    test("test_component_green_advances_only_on_its_own_pass_new_ref", () => {
        expect(green()).toBe("");
        expect(promote().status).toBe(0);
        expect(green(), "a missing ref is created at HEAD").toBe(head());
    });

    test("test_component_green_advances_only_on_its_own_pass_existing_ref_without_force", () => {
        expect(promote().status).toBe(0);
        const before = green();
        git(work, "commit", "-q", "--allow-empty", "-m", "second");
        expect(promote().status).toBe(0);
        expect(green(), "a fast-forward advances the ref").toBe(head());
        expect(green()).not.toBe(before);
        // A green ref that is not an ancestor of HEAD is never moved: the push is not forced.
        git(work, "checkout", "-q", "--detach", before);
        git(work, "commit", "-q", "--allow-empty", "-m", "elsewhere");
        const moved = green();
        expect(promote().status).not.toBe(0);
        expect(green()).toBe(moved);
    });
});
