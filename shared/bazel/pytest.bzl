"""One py_test per test file of a folder, run by pytest over the files of the whole monorepo.

A test that cannot run in the sandbox is listed with the reason, never tagged silently.
"""

load("@pypi//:requirements.bzl", "requirement")
load("@rules_python//python:defs.bzl", "py_test")

def pytest_suite(hermetic = [], sandboxed_off = {}, networked = {}, mise_only = {}, tree_wide = [], directory = "tests", data = [], test_data = {}):
    """Declares one test per file in `hermetic`; the files not yet hermetic stay under mise until converted.

    Args:
        hermetic: the test files that need nothing outside the sandbox.
        sandboxed_off: test file to the reason it needs tools of the machine; run without the sandbox.
        networked: test file to the reason it needs the network; run in the sandbox with the network.
        mise_only: test file to the reason it cannot run inside Bazel (it starts Bazel, which the running one locks); the `test` task of the folder runs it, and the coverage test of shared/tests counts it as named.
        tree_wide: the test files of `sandboxed_off` that read the whole tree, which no declared data can name; tagged `tree-wide`, every change runs them (components:show).
        directory: the folder of the test files, relative to the package.
        data: more files the tests read.
        test_data: test file to the files of other folders it reads, so that a change of them makes it affected.
    """
    tests = {t: [] for t in hermetic}
    tests.update({t: ["no-sandbox", "local"] for t in sandboxed_off})
    tests.update({t: ["requires-network"] for t in networked})
    for t in tree_wide:
        if t not in sandboxed_off:
            fail("%s is tree-wide but not in sandboxed_off" % t)
        tests[t] = tests[t] + ["tree-wide"]
    for test, tags in tests.items():
        py_test(
            name = test.removesuffix(".py"),
            srcs = [directory + "/" + test, "//shared/bazel:pytest_main.py"],
            main = "//shared/bazel:pytest_main.py",
            args = ["$(rootpath %s/%s)" % (directory, test)],
            tags = tags,
            # A test outside the sandbox finds the tools of the machine (mise's PATH) and its configuration.
            env_inherit = ["PATH", "HOME"] if "no-sandbox" in tags else [],
            data = [":component"] + data + test_data.get(test, []),
            deps = [requirement("pytest"), requirement("pyyaml")],
            imports = [directory],
            # A test that runs the tools of the machine or reads the whole tree takes longer.
            size = "small" if not tags else "medium",
        )
