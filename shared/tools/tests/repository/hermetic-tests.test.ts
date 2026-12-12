// Every test runs in the sandbox of Bazel with declared inputs; the exceptions are a register that may
// only shrink. The logic is in src/lib/hermetic-tests.ts; here it reads the tree as this test's sandbox
// declares it (TREE of shared/bazel/node.bzl), and the companion feeds it the same tree made wrong.
import { readFileSync } from "node:fs";
import { join } from "node:path";

import { describe, expect, test } from "vitest";

import { FileError } from "../../../core/src/index.ts";
import { fitness } from "../../../core/src/testing.ts";
import {
    type Exception,
    escapes,
    hermeticFaults,
    type Input,
    outsideTests,
    parseRegister,
    readTree,
    type Tree,
} from "../../src/lib/hermetic-tests.ts";
import { MONOREPO, SHARED } from "../helpers/tree-roots.ts";

const REGISTER_FILE = join(SHARED, "tests", "not-hermetic.toml");
const tree = readTree(MONOREPO);
const register = parseRegister(
    REGISTER_FILE,
    readFileSync(REGISTER_FILE, "utf8"),
);

const bazel = (entries: Record<string, string>): Map<string, string> =>
    new Map(Object.entries(entries));
const outside = (path: string): Exception => ({
    kind: "outside",
    path,
    reads: "git",
    fix: "declare",
    effort: "S",
});

describe("the tests that run outside the sandbox", () => {
    const small: Tree = {
        tests: [
            "a/tests/unit.test.ts",
            "a/tests/tree/whole.test.ts",
            "b/tests/lonely.test.ts",
            "c.test.ts",
        ],
        bazel: bazel({
            "BUILD.bazel": 'filegroup(name = "files")',
            "a/BUILD.bazel": "node_package(vitest_test = vitest.vitest_test)",
            "b/BUILD.bazel": '# node_package(\nfilegroup(name = "x")',
        }),
    };

    test("are those of tests/tree/, of a package with no test, and outside every package", () => {
        expect(outsideTests(small)).toEqual([
            "a/tests/tree/whole.test.ts",
            "b/tests/lonely.test.ts",
            "c.test.ts",
        ]);
    });

    test("a tag that escapes the sandbox is found, a harmless one is not", () => {
        expect(
            escapes(
                bazel({
                    "x.bzl": 'tags = ["manual", "no-sandbox"],\nlocal = True',
                    "y/BUILD.bazel": 'tags = ["manual"]',
                }),
            ),
        ).toEqual(["x.bzl:local", "x.bzl:no-sandbox"]);
    });

    test("the register cannot grow above its ceiling, and its ceiling follows it down", () => {
        const single: Tree = {
            tests: ["a/tests/tree/one.test.ts"],
            bazel: bazel({ "a/BUILD.bazel": "node_package(x)" }),
        };
        const one = [outside("a/tests/tree/one.test.ts")];
        expect(
            hermeticFaults({
                tree: single,
                register: { ceiling: 1, exceptions: one },
            }),
        ).toEqual([]);
        expect(
            hermeticFaults({
                tree: single,
                register: { ceiling: 0, exceptions: one },
            }),
        ).toEqual([
            "the register holds 1 exceptions, above its ceiling of 0: it may only shrink",
        ]);
        expect(
            hermeticFaults({
                tree: single,
                register: { ceiling: 2, exceptions: one },
            }),
        ).toEqual([
            "the register holds 1 exceptions: lower its ceiling from 2 to 1",
        ]);
    });
});

describe("the register", () => {
    test("is read with its ceiling and its exceptions", () => {
        expect(register.exceptions.length).toBe(register.ceiling);
    });

    test("fails with the file and the field", () => {
        expect(() => parseRegister("r.toml", "ceiling = -1")).toThrow(
            FileError,
        );
        expect(() =>
            parseRegister(
                "r.toml",
                'ceiling = 1\n[[exception]]\nkind = "outside"\npath = "p"\nreads = "r"\nfix = "f"\neffort = "S"\ntag = "local"',
            ),
        ).toThrow("r.toml: exception[0].tag");
        expect(() =>
            parseRegister(
                "r.toml",
                'ceiling = 1\n[[exception]]\nkind = "later"\npath = "p"\nreads = "r"\nfix = "f"\neffort = "S"',
            ),
        ).toThrow("r.toml: exception[0].kind");
    });
});

test("the tree is seen whole in the sandbox, not an empty folder that passes", () => {
    expect(tree.bazel.has("BUILD.bazel")).toBe(true);
    expect(tree.bazel.has("shared/bazel/node.bzl")).toBe(true);
    expect(tree.tests).toContain(
        "shared/tools/tests/repository/hermetic-tests.test.ts",
    );
    expect(tree.tests.length).toBeGreaterThan(100);
});

// The violation is the real tree made wrong twice: a test of tests/repository/ taken back to tests/tree/,
// and the tag that lets the tests of OpenTofu reach the network dropped from the register.
const MOVED = "shared/tools/tests/repository/hermetic-tests.test.ts";
const violating: Input = {
    tree: {
        tests: tree.tests.map((path) =>
            path === MOVED ? path.replace("/repository/", "/tree/") : path,
        ),
        bazel: tree.bazel,
    },
    register: {
        ceiling: register.ceiling - 1,
        exceptions: register.exceptions.filter(
            (exception) => exception.kind !== "escape",
        ),
    },
};

fitness("everyTestRunsInTheSandboxWithDeclaredInputs", {
    check: hermeticFaults,
    conforming: { tree, register },
    violating: {
        input: violating,
        violations: [
            "shared/tools/tests/tree/hermetic-tests.test.ts: runs outside the sandbox of Bazel; declare what it reads and run it in a Bazel test (tests/repository/ for one that reads the whole tree), the register of exceptions may not grow",
            "shared/bazel/tofu.bzl:requires-network: the tag takes a test out of the sandbox; declare what the test needs instead, the register of exceptions may not grow",
        ],
    },
});
