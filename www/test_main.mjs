// The test of the site under Bazel: the build of `npm run build` (Tailwind, Eleventy, the Faro bundle) in a copy of the folder, then its tests, with the collector on and with its flag off.
// The packages are those of the pnpm lock, linked by Bazel as node_modules of this folder; nothing is installed.
import { spawnSync } from "node:child_process";
import {
    cpSync,
    mkdtempSync,
    readFileSync,
    readdirSync,
    realpathSync,
    symlinkSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";

// The Node of the toolchain, not the launcher script of rules_js.
const node = process.env.JS_BINARY__NODE_BINARY
    ? resolve(process.env.JS_BINARY__NODE_BINARY)
    : process.execPath;
const source = process.cwd();
const work = mkdtempSync(join(process.env.TEST_TMPDIR ?? tmpdir(), "www-"));

cpSync(source, work, {
    recursive: true,
    dereference: true,
    filter: (path) => !/(^|\/)node_modules$/.test(path),
});
symlinkSync(
    realpathSync(join(source, "node_modules")),
    join(work, "node_modules"),
);

/** The file a package of node_modules offers as the command `name`. */
function bin(pkg, name) {
    const { bin } = JSON.parse(
        readFileSync(join(work, "node_modules", pkg, "package.json"), "utf8"),
    );
    return join(
        work,
        "node_modules",
        pkg,
        typeof bin === "string" ? bin : bin[name],
    );
}

function run(args, env = {}) {
    const { status } = spawnSync(node, args, {
        cwd: work,
        stdio: "inherit",
        env: { ...process.env, ...env },
    });
    if (status !== 0) process.exit(status ?? 1);
}

run([
    bin("tailwindcss", "tailwindcss"),
    "-i",
    "./src/assets/css/input.css",
    "-o",
    "./src/assets/css/site.css",
    "--minify",
]);
const tests = [
    "--test",
    ...readdirSync(join(work, "tests"))
        .filter((f) => f.endsWith(".mjs"))
        .map((f) => join("tests", f)),
];

// The site is built and tested with the collector on (the default) and with the flag off.
for (const TELEMETRY of ["on", "off"]) {
    run([bin("@11ty/eleventy", "eleventy")], { TELEMETRY });
    run(["faro/bundle.mjs"], { COMMIT_COUNT: "0", TELEMETRY });
    run(tests, { TELEMETRY });
}
