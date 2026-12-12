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
            exclude = ["BUILD.bazel", ".cache/**", "**/node_modules/**", "bazel-*/**"],
        ),
        visibility = ["//visibility:public"],
    )
    # The BUILD file, apart from the files so that a change to it does not change the component: the
    # tests that read the whole tree declare it (TREE of shared/bazel/node.bzl).
    native.filegroup(
        name = "build",
        srcs = ["BUILD.bazel"],
        visibility = ["//visibility:public"],
    )
    # The configuration a check of another folder reads (a coverage floor, the tasks), so that the
    # check can declare it and run when it changes.
    native.exports_files(
        native.glob(["package.json", "mise.toml", "vitest.config.ts"], allow_empty = True),
        visibility = ["//visibility:public"],
    )
    native.filegroup(
        name = "component",
        srcs = [":files"] + [dep + ":component" for dep in deps],
        visibility = ["//visibility:public"],
    )
    native.test_suite(name = "tests")
