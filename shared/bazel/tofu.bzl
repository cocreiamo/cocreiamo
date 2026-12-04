"""One sh_test per OpenTofu unit of a folder, run by the pinned `tofu test`."""

load("@rules_shell//shell:sh_test.bzl", "sh_test")

def tofu_suite(units):
    """Declares one test per unit, a directory with a tests/ directory of *.tftest.hcl files.

    Args:
        units: the unit directories, relative to the package.
    """
    for unit in units:
        sh_test(
            name = "tofu_" + unit.replace("/", "_"),
            srcs = ["//shared/bazel:tofu_test.sh"],
            args = ["$(rootpath //shared/bazel:tofu)", native.package_name() + "/" + unit],
            data = ["//shared/bazel:tofu", ":component"],
            # `tofu init` downloads the providers the unit declares; a mirror in Bazel is a later step.
            tags = ["requires-network"],
            size = "large",
        )
