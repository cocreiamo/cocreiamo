// The Vitest run of `repository_test` (node.bzl). Its sources are links from the runfiles to the checkout, which has no
// node_modules: the links are kept, so a module resolves its packages in the runfiles, beside the link.
// No import: a config is bundled from where it really is, and the checkout has no vitest to import.
export default {
    resolve: { preserveSymlinks: true },
    test: { include: ["tests/repository/**/*.test.ts"], testTimeout: 300_000 },
};
