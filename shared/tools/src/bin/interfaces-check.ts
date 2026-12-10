// `mise run interfaces:check` and `interfaces:test`: interfaces_check.py check|test [--root DIR]
import { resolve } from "node:path";
import { parseArgs } from "node:util";

import { main } from "../../../core/src/index.ts";
import {
    componentsOf,
    faultsOf,
    runContractTests,
} from "../lib/interfaces-check.ts";

await main(() => {
    const { values, positionals } = parseArgs({
        options: { root: { type: "string" } },
        allowPositionals: true,
    });
    const [action, ...extra] = positionals;
    if ((action !== "check" && action !== "test") || extra.length > 0)
        throw new Error("usage: interfaces-check.ts check|test [--root DIR]");
    const root = resolve(values.root ?? ".");
    const folders = componentsOf(root);
    const faults =
        action === "check"
            ? faultsOf(root, folders)
            : runContractTests(root, folders);
    for (const fault of faults) console.error(fault);
    if (faults.length > 0) process.exitCode = 1;
});
