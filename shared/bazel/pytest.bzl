"""One py_test per test file of a folder, run by pytest over the files of the whole monorepo."""

load("@pypi//:requirements.bzl", "requirement")
load("@rules_python//python:defs.bzl", "py_test")

def pytest_suite(hermetic, data = []):
    """Declares one test per file in `hermetic`; the files not yet hermetic stay under mise until converted.

    Args:
        hermetic: the test files that need nothing outside the sandbox.
        data: more files the tests read.
    """
    for test in hermetic:
        py_test(
            name = test.removesuffix(".py"),
            srcs = ["tests/" + test, "//shared/bazel:pytest_main.py"],
            main = "//shared/bazel:pytest_main.py",
            args = ["$(rootpath tests/%s)" % test],
            data = ["//:files"] + native.glob(["**"], exclude = ["BUILD.bazel"]) + data,
            deps = [requirement("pytest"), requirement("pyyaml")],
            imports = ["tests"],
            size = "small",
        )
