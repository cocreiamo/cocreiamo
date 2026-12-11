"""The npm tests of a workspace, run by aspect_rules_js with the packages of the pnpm lock: nothing is installed on the machine."""

load("@aspect_rules_js//js:defs.bzl", "js_test")
load("@npm//:defs.bzl", "npm_link_all_packages")

# What every test of the monorepo reads at run time besides its own package: the typed core every command imports.
CORE = "//shared/core:sources"

def node_package(vitest_test, deps = [], core = True):
    """Declares everything a package with a package.json needs: its links to the npm store, its files and its Vitest run.

    This one macro replaces the block that every package used to copy by hand. The tests of
    `tests/tree/` read the whole tree and run tools of the machine, so they are not in the hermetic run;
    `mise run typed:check` runs them. The test tests/tree/bazel-consistency.test.ts
    fails on a package that does not call it.

    Args:
        vitest_test: the `vitest_test` macro of the workspace's `@npm//<workspace>:vitest/package_json.bzl`.
        deps: more data the tests read, of other packages (for example `//shared:schemas`).
        core: whether the tests read the typed core sources (every package but the core itself).
    """
    npm_link_all_packages(name = "node_modules")
    native.filegroup(
        name = "files",
        srcs = native.glob(
            ["**"],
            exclude = [
                "node_modules/**",
                ".cache/**",
                "tests/tree/**",
            ],
        ),
    )
    vitest_test(
        name = "npm_test",
        args = [
            "run",
            "--exclude",
            "tests/tree/**",
        ],
        chdir = native.package_name(),
        data = [":files", ":node_modules"] + ([CORE] if core else []) + deps,
        size = "medium",
    )

def vitest_suite(vitest_test, data = []):
    """Declares the Vitest run of the workspace of this package.

    Args:
        vitest_test: the `vitest_test` macro of the workspace's `@npm//<workspace>:vitest/package_json.bzl`.
        data: more files the tests read, of other packages.
    """
    vitest_test(
        name = "npm_test",
        args = ["run"],
        chdir = native.package_name(),
        data = data + [":files", ":node_modules", "//shared/core:sources"],
        size = "large",
    )

def node_tests(name, tests, data = []):
    """Declares the files of the `node:test` runner of this package as one test.

    Args:
        name: the name of the test.
        tests: the test files, relative to the package.
        data: more files the tests read.
    """
    js_test(
        name = name,
        entry_point = "//shared/bazel:node_tests_main",
        args = tests,
        chdir = native.package_name(),
        data = tests + data + [":files", ":node_modules", "//shared/core:sources"],
        size = "large",
    )
