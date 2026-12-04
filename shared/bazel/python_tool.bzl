"""A Python tool of the monorepo as a target that a mise task runs with `bazelisk run`."""

load("@rules_python//python:defs.bzl", "py_binary")

def python_tool(name, main, data = [], **kwargs):
    """Declares the tool whose entry point is `main`.

    The tools find their sibling modules from the path of their own file, so the siblings are data.

    Args:
        name: the name of the target.
        main: the file with the entry point.
        data: the files of the siblings the tool imports.
        **kwargs: passed to the binary.
    """
    py_binary(
        name = name,
        srcs = [main],
        main = main,
        data = data,
        visibility = ["//visibility:public"],
        **kwargs
    )
