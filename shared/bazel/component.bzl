"""A component of the monorepo: a folder released on its own, with the components it depends on."""

def component(deps = []):
    """Declares the files of the folder, its place in the graph and the suite of its tests.

    Args:
        deps: the components this one depends on, as package labels.
    """
    native.filegroup(
        name = "files",
        srcs = native.glob(
            ["**"],
            exclude = ["BUILD.bazel", ".cache/**", "**/__pycache__/**", "**/node_modules/**", "bazel-*/**"],
        ),
        visibility = ["//visibility:public"],
    )
    native.exports_files(native.glob(["package.json"], allow_empty = True), visibility = ["//visibility:public"])
    native.filegroup(
        name = "component",
        srcs = [":files"] + [dep + ":component" for dep in deps],
        visibility = ["//visibility:public"],
    )
    native.test_suite(name = "tests")
