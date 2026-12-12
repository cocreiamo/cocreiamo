// `mise run generate` and `catalog:check`: catalog.ts write|check [--root DIR]
import { readFileSync } from "node:fs";
import { join, resolve } from "node:path";
import { parseArgs } from "node:util";

import { platform } from "../../../../.github/tools/src/generated/workers.ts";
import { facts, main } from "../../../core/src/index.ts";
import { faultsOf, write, type Declared } from "../lib/catalog.ts";

await main(() => {
    const { values, positionals } = parseArgs({
        options: { root: { type: "string" } },
        allowPositionals: true,
    });
    const [action, ...extra] = positionals;
    if ((action !== "write" && action !== "check") || extra.length > 0)
        throw new Error("usage: catalog.ts write|check [--root DIR]");
    const root = resolve(values.root ?? ".");
    const forks = (
        JSON.parse(
            readFileSync(
                join(
                    root,
                    "infrastructure/source-control/forks.generated.json",
                ),
                "utf8",
            ),
        ) as { forks: string[] }
    ).forks;
    const declared: Declared = {
        catalog: facts.catalog,
        repositories: [...Object.keys(facts.repositories), ...forks],
        hostnames: Object.values(platform.workers).map(
            (worker) => new URL(worker.smokeUrl).hostname,
        ),
    };
    if (action === "write") {
        for (const path of write(root, declared)) console.log(`wrote ${path}`);
        return;
    }
    const faults = faultsOf(root, declared);
    for (const fault of faults) console.error(fault);
    if (faults.length > 0) process.exitCode = 1;
});
