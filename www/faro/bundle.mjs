import { execFileSync } from "node:child_process";

import { build } from "esbuild";

// The version the site reports is 0.0.<commits of the repository>.
// A build without the history (the sandbox of Bazel) gives the count in COMMIT_COUNT.
const commits =
    process.env.COMMIT_COUNT ??
    execFileSync("git", ["rev-list", "--count", "HEAD"], {
        encoding: "utf8",
    }).trim();

await build({
    entryPoints: ["faro/entry.js"],
    outfile: "_site/assets/js/faro.js",
    bundle: true,
    minify: true,
    format: "iife",
    target: "es2020",
    legalComments: "none",
    logLevel: "warning",
    define: { SITE_VERSION: JSON.stringify(`0.0.${commits}`) },
});
