/**
 * The flags of a Node a test starts: in the runfiles of Bazel the sources are links to the checkout, which has no
 * node_modules, so the child keeps the links and resolves its packages beside them. Outside Bazel they change nothing.
 */
export const KEEP_LINKS = ["--preserve-symlinks", "--preserve-symlinks-main"];
