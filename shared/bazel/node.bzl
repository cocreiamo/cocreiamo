"""One test per npm workspace: a clean install of the lock, then the workspace's own `npm test`."""

load("@rules_shell//shell:sh_test.bzl", "sh_test")

def node_suite(workspace, build = False):
    """Declares the test of the workspace of this package, run with the Node of the Bazel toolchain.

    Args:
        workspace: the folder of the workspace, relative to the root, as the root package.json lists it.
        build: whether the tests read what `npm run build` writes, so the build runs first.
    """
    sh_test(
        name = "npm_test",
        srcs = ["//shared/bazel:node_test.sh"],
        args = ["$(NODE_PATH)", workspace] + (["build"] if build else []),
        data = [":component", "//:npm_lock", "@rules_nodejs//nodejs:current_node_toolchain"],
        toolchains = ["@rules_nodejs//nodejs:current_node_toolchain"],
        # The install downloads the packages of package-lock.json; the aspect_rules_js translation of the lock replaces this.
        tags = ["requires-network"],
        size = "large",
    )
