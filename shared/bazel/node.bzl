"""The npm packages of the monorepo in Bazel: their links to the npm store and their Vitest run, with nothing installed on the machine.

Gazelle (aspect_gazelle_prebuilt, the `gazelle` target of the root BUILD.bazel) writes the BUILD files of the
TypeScript packages: a `ts_project` for the sources and one for the tests, which type-check them with the
TypeScript of the lock (rules_ts), and the links to the npm store. The root BUILD.bazel maps the links it would
write (`npm_link_all_packages`) to `node_package` (`# gazelle:map_kind`), so this one macro adds what Gazelle
cannot see: the Vitest run and the files it reads at run time. Node strips the types at run time, so the tests
run the sources as they are; the `ts_project` targets emit nothing (`noEmit` of tsconfig.json).
"""

load("@aspect_rules_js//js:defs.bzl", "js_test")
load("@npm//:defs.bzl", "npm_link_all_packages")

# What every test of the monorepo reads at run time besides its own package, and nowhere else: the typed core
# every command imports by a relative path, the JSON Schemas it reads its types from, and the root tsconfig.json
# those sources are read with.
RUNTIME = ["//shared/core:sources", "//shared:schemas", "//:tsconfig_json"]

def _runtime(package):
    return [label for label in RUNTIME if not label.startswith("//%s:" % package)]

def node_package(name, vitest_test = None, data = [], size = "medium"):
    """Links the npm packages of a package.json and, when given its Vitest, declares its test.

    The tests of `tests/tree/` read the whole tree and run tools of the machine, so they are not in the
    hermetic run; `mise run typed:check` runs them. The test tests/tree/bazel-consistency.test.ts fails on a
    workspace package whose BUILD.bazel has no `npm_test`.

    Args:
        name: the name of the links, `node_modules` (Gazelle writes it).
        vitest_test: the `vitest_test` macro of the workspace's `@npm//<workspace>:vitest/package_json.bzl`;
            None for a package.json with no Vitest (the root, the site).
        data: more files the tests read, of other packages (for example the helpers of the Workers).
        size: the size of the test.
    """
    npm_link_all_packages(name = name)
    if vitest_test == None:
        return
    native.filegroup(
        name = "npm_test_files",
        srcs = native.glob(
            ["**"],
            exclude = [
                "BUILD.bazel",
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
        data = [":npm_test_files", ":" + name] + _runtime(native.package_name()) + data,
        size = size,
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
        data = tests + data + [":npm_test_files", ":node_modules"] + _runtime(native.package_name()),
        size = "large",
    )
