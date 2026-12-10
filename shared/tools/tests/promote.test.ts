// components:promote: the green ref of a component advances only on its own pass.
//
// The command runs against stand-ins for `bazelisk`, `mise`, `git` and `gh`: a red test or a red
// check must leave the ref untouched, which shows as no call to `gh api`.
import { rmSync } from "node:fs";
import { resolve } from "node:path";
import { afterEach, beforeEach, describe, expect, test } from "vitest";

import { scratch } from "./helpers/scratch-repo.ts";
import { StandIns } from "./helpers/standins.ts";

const PROMOTE = resolve(
    import.meta.dirname,
    "..",
    "src",
    "bin",
    "components-promote.ts",
);
const SHA = "0123456789abcdef0123456789abcdef01234567";
const PACKAGES = "services/status\nshared";

let directory = "";
let tools: StandIns;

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
    tools.add("git", `echo ${SHA}`);
    tools.add(
        "gh",
        `case "$*" in
  *--method*) exit 0;;
  *) [ -f "$FAKE_DIR/ref_exists" ];;
esac`,
    );
    tools.file("packages", `${PACKAGES}\n`);
    tools.file("tests", "//shared:test_a\n//services/status:test_b\n");
});
afterEach(() => {
    rmSync(directory, { recursive: true, force: true });
});

function promote(folder = "services/status") {
    return tools.run([process.execPath, PROMOTE, folder], {
        env: { GITHUB_REPOSITORY: "o/r" },
    });
}

const writes = () =>
    tools.calls("gh").filter((call) => call.includes("--method"));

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
        expect(result.stdout).toContain(`green/services/status -> ${SHA}`);
    });

    test("test_component_green_advances_only_on_its_own_pass_detects_violation", () => {
        // A red test of any package of the component leaves the ref where it was.
        tools.file("red_test");
        const result = promote();
        expect(result.status).not.toBe(0);
        expect(writes()).toEqual([]);
        expect(tools.calls("mise"), "no check runs after a red test").toEqual(
            [],
        );
    });

    test("test_component_green_advances_only_on_its_own_pass_red_check", () => {
        tools.file("red_checks", "//shared:check\n");
        const result = promote();
        expect(result.status).not.toBe(0);
        expect(writes()).toEqual([]);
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
        expect(promote().status).toBe(0);
        const [call, ...others] = writes();
        expect(others).toEqual([]);
        expect(call).toContain("--method POST");
        expect(`${call ?? ""} `).toContain("git/refs ");
        expect(call).toContain(`sha=${SHA}`);
        expect(call).toContain("ref=refs/heads/green/services/status");
    });

    test("test_component_green_advances_only_on_its_own_pass_existing_ref_without_force", () => {
        tools.file("ref_exists");
        expect(promote().status).toBe(0);
        const [call, ...others] = writes();
        expect(others).toEqual([]);
        expect(call).toContain("--method PATCH");
        expect(call).toContain("git/refs/heads/green/services/status");
        expect(
            call,
            "a ref that is not a fast-forward must be refused",
        ).toContain("force=false");
    });
});
