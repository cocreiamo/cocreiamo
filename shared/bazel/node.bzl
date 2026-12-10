"""The npm tests of a workspace, run by aspect_rules_js with the packages of the pnpm lock: nothing is installed on the machine."""

load("@aspect_rules_js//js:defs.bzl", "js_test")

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
