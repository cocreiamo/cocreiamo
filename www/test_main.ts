// The test of the site under Bazel: the build of `npm run build` (Tailwind, Eleventy, the Faro bundle) in a copy of the folder, then its tests, with the collector on and with its flag off.
// The packages are those of the pnpm lock, linked by Bazel as node_modules of this folder; nothing is installed.
import { commandRunner } from "../shared/core/src/process.ts";
import {
    cpSync,
    mkdirSync,
    mkdtempSync,
    readFileSync,
    readdirSync,
    realpathSync,
    symlinkSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";

// The Node of the toolchain, not the launcher script of rules_js.
const node = process.env["JS_BINARY__NODE_BINARY"]
    ? resolve(process.env["JS_BINARY__NODE_BINARY"])
    : process.execPath;
const source = process.cwd();
// The copy keeps the place of the folder in the monorepo: the build imports the flags and the one process adapter
// of shared/core by a relative path, so the copy brings the core beside it, with the packages it imports.
const root = mkdtempSync(join(process.env["TEST_TMPDIR"] ?? tmpdir(), "www-"));
const work = join(root, "www");
const core = join("shared", "core");
mkdirSync(join(root, core), { recursive: true });
for (const part of ["src", "package.json"])
    cpSync(resolve(source, "..", core, part), join(root, core, part), {
        recursive: true,
        dereference: true,
    });
symlinkSync(
    realpathSync(resolve(source, "..", core, "node_modules")),
    join(root, core, "node_modules"),
);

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
function bin(pkg: string, name: string): string {
    const { bin: command } = JSON.parse(
        readFileSync(join(work, "node_modules", pkg, "package.json"), "utf8"),
    ) as { bin: string | Record<string, string> };
    return join(
        work,
        "node_modules",
        pkg,
        typeof command === "string" ? command : (command[name] ?? ""),
    );
}

function run(args: string[], env: Record<string, string> = {}): void {
    const { status } = commandRunner.run(node, args, {
        cwd: work,
        stdio: "inherit",
        env: { ...process.env, ...env },
    });
    if (status !== 0)
        throw new Error(`${args.join(" ")} exited with ${status}`);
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
        .filter((f) => f.endsWith(".ts"))
        .map((f) => join("tests", f)),
];

// The site is built and tested with the collector on (the default) and with the flag off.
for (const TELEMETRY of ["on", "off"]) {
    run([bin("@11ty/eleventy", "eleventy"), "--config=eleventy.config.ts"], {
        TELEMETRY,
    });
    run(["faro/bundle.ts"], { COMMIT_COUNT: "0", TELEMETRY });
    run(tests, { TELEMETRY });
}
