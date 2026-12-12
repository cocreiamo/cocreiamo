"""The npm tests of a workspace, run by aspect_rules_js with the packages of the pnpm lock: nothing is installed on the machine."""

load("@aspect_rules_js//js:defs.bzl", "js_test")
load("@npm//:defs.bzl", "npm_link_all_packages")

# What every test of the monorepo reads at run time besides its own package: the typed core every command imports.
CORE = "//shared/core:sources"

# Every file of the monorepo outside third_party/, by the files of each package: what a test of
# `tests/repository/` reads. A glob stops at the boundary of a package, so a new package adds its groups here.
TREE = [
    "//:files",
    "//.github/tools:files",
    "//.github/tools:tree_tests",
    "//anima:build",
    "//anima:files",
    "//architecture:build",
    "//architecture:files",
    "//architecture/tools:files",
    "//infrastructure:build",
    "//infrastructure:files",
    "//infrastructure/tools:files",
    "//infrastructure/tools:tree_tests",
    "//releases:build",
    "//releases:files",
    "//releases/tools:files",
    "//releases/tools:tree_tests",
    "//services:files",
    "//services/build-cache:build",
    "//services/build-cache:files",
    "//services/sites:build",
    "//services/sites:files",
    "//services/status:build",
    "//services/status:files",
    "//shared:build",
    "//shared:files",
    "//shared/bazel:files",
    "//shared/core:files",
    "//shared/tools:files",
    "//www:build",
    "//www:files",
]

def repository_args():
    """The Vitest arguments of `repository_test`: the root is the package in the runfiles and the config keeps its links.

    The config of the package sets its root from where its file really is, the checkout, which has no node_modules;
    `vitest.repository.config.ts` keeps the links of the runfiles, so a module resolves its packages beside the link.

    Returns:
        The arguments, with the config's path relative to the package.
    """
    up = "/".join([".."] * len(native.package_name().split("/")))
    return ["run", "--root", ".", "--config", up + "/shared/bazel/vitest.repository.config.ts"]

def node_package(vitest_test, deps = [], core = True):
    """Declares everything a package with a package.json needs: its links to the npm store, its files and its Vitest runs.

    This one macro replaces the block that every package used to copy by hand. Every test runs in the
    sandbox with declared inputs (requirement everyTestRunsInTheSandboxWithDeclaredInputs):
    `npm_test` runs the tests that read only their package, the core and `deps`; `repository_test` runs
    those of `tests/repository/`, which read the whole tree and declare it, `TREE`. The tests of
    `tests/tree/` still run tools of the machine or read git, outside the sandbox; each is an exception of
    `shared/tests/not-hermetic.toml`, which may only shrink, and `mise run typed:check` runs them. The test
    tests/tree/bazel-consistency.test.ts fails on a package that does not call this macro.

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
            ],
        ),
        visibility = ["//visibility:public"],
    )
    native.filegroup(
        name = "unit_files",
        srcs = native.glob(
            ["**"],
            exclude = [
                "node_modules/**",
                ".cache/**",
                "tests/tree/**",
                "tests/repository/**",
            ],
        ),
    )
    vitest_test(
        name = "npm_test",
        args = [
            "run",
            "--exclude",
            "tests/tree/**",
            "--exclude",
            "tests/repository/**",
        ],
        chdir = native.package_name(),
        data = [":unit_files", ":node_modules"] + ([CORE] if core else []) + deps,
        size = "medium",
    )
    if native.glob(["tests/repository/*.test.ts"], allow_empty = True):
        vitest_test(
            name = "repository_test",
            args = repository_args(),
            chdir = native.package_name(),
            data = [":node_modules"] + ([CORE] if core else []) + deps + TREE,
            # rules_js copies a source file of `data` to the output tree only from its own package, and the
            # tree is every package: the files enter the runfiles as they are, where the test reads them.
            copy_data_to_bin = False,
            size = "large",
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
