import { execFileSync } from "node:child_process";
import { readFileSync, rmSync, writeFileSync } from "node:fs";

import { build } from "esbuild";

import { headersFor, telemetryOn } from "./flag.ts";

// The headers of this build, for the state of the flag TELEMETRY (on unless "off"), are written to _headers.json;
// with the flag off no bundle is written and the policy allows no connection.
const on = await telemetryOn(process.env);
const headers = JSON.parse(readFileSync("headers.json", "utf8")) as Record<
    string,
    string
>;
writeFileSync(
    "_headers.json",
    `${JSON.stringify(headersFor(headers, on), null, 4)}\n`,
);
// The same headers, in the file Cloudflare reads them from.
writeFileSync(
    "_site/_headers",
    [
        "/*",
        ...Object.entries(headersFor(headers, on)).map(
            ([name, value]) => `  ${name}: ${value}`,
        ),
        "/assets/*",
        "  Cache-Control: public, max-age=300",
        "",
    ].join("\n"),
);
if (!on) rmSync("_site/assets/js/faro.js", { force: true });

// The footer script writes the year of the visit; a script of the browser, built from its typed source.
await build({
    entryPoints: ["src/scripts/year.ts"],
    outfile: "_site/assets/js/year.js",
    bundle: true,
    minify: true,
    format: "iife",
    target: "es2020",
    logLevel: "warning",
});

function countCommits(): string {
    return execFileSync("git", ["rev-list", "--count", "HEAD"], {
        encoding: "utf8",
    }).trim();
}

if (on) {
    // The version the site reports is 0.0.<commits of the repository>.
    // A build without the history gives the count in COMMIT_COUNT.
    const commits = process.env["COMMIT_COUNT"] ?? countCommits();

    await build({
        entryPoints: ["faro/entry.ts"],
        outfile: "_site/assets/js/faro.js",
        bundle: true,
        minify: true,
        format: "iife",
        target: "es2020",
        legalComments: "none",
        logLevel: "warning",
        define: { SITE_VERSION: JSON.stringify(`0.0.${commits}`) },
    });
}
