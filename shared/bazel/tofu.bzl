"""One test per OpenTofu unit of a folder, run by the pinned `tofu test` through the typed tool."""

load("@bazel_skylib//rules:native_binary.bzl", "native_test")

def tofu_suite(units):
    """Declares one test per unit, a directory with a tests/ directory of *.tftest.hcl files.

    Args:
        units: the unit directories, relative to the package.
    """
    for unit in units:
        native_test(
            name = "tofu_" + unit.replace("/", "_"),
            src = "//shared/tools:tofu_test",
            args = ["$(rootpath //shared/bazel:tofu)", native.package_name() + "/" + unit],
            data = ["//shared/bazel:tofu", ":component"],
            env = {"BAZEL_BINDIR": "."},
            # `tofu init` downloads the providers the unit declares; a mirror in Bazel is a later step.
            tags = ["requires-network"],
            size = "large",
        )
