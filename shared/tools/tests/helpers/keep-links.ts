/**
 * How a test starts a Node: in the runfiles of Bazel the sources are links to the checkout, which has no
 * node_modules, so the child keeps the links and resolves its packages beside them. Outside Bazel neither changes
 * anything.
 */
import { realpathSync } from "node:fs";
import { createRequire } from "node:module";
import { dirname, resolve } from "node:path";

export const KEEP_LINKS = ["--preserve-symlinks", "--preserve-symlinks-main"];

// A kept link hides what a package depends on, which the store of the packages holds beside the package's real
// folder (ajv requires fast-deep-equal from there): the child is told to look there too.
const fromCore = createRequire(
    resolve(import.meta.dirname, "../../../core/package.json"),
);
export const STORE_ENV = {
    NODE_PATH: dirname(
        dirname(realpathSync(fromCore.resolve("ajv/package.json"))),
    ),
};
