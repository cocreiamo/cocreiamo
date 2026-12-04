// Runs test files of the `node:test` runner in one process: each file registers its tests when imported.
import { resolve } from "node:path";
import { pathToFileURL } from "node:url";

// A test that starts `process.execPath` with an environment of its own gets the Node of the toolchain, not the launcher script of rules_js.
if (process.env.JS_BINARY__NODE_BINARY)
    process.execPath = resolve(process.env.JS_BINARY__NODE_BINARY);

for (const file of process.argv.slice(2)) {
    await import(pathToFileURL(resolve(file)).href);
}
