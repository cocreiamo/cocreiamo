import { execFileSync } from "node:child_process";
import { readFileSync, rmSync, writeFileSync } from "node:fs";

import { build } from "esbuild";

import { headersFor, telemetryOn } from "./flag.js";

// The headers of this build, for the state of the flag TELEMETRY (on unless "off"), are written to _headers.json;
// with the flag off no bundle is written and the policy allows no connection.
const on = telemetryOn(process.env);
const headers = JSON.parse(readFileSync("headers.json", "utf8"));
writeFileSync(
    "_headers.json",
    `${JSON.stringify(headersFor(headers, on), null, 4)}\n`,
);
if (!on) {
    rmSync("_site/assets/js/faro.js", { force: true });
    process.exit(0);
}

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
