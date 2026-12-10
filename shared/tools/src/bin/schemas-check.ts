// `mise run schemas:check [-- --root DIR]`: every configuration file that is not code has a schema in
// the map, and every schema of the map exists; `cue vet` (`mise run typed:vet`) matches them.
import { resolve } from "node:path";
import { parseArgs } from "node:util";

import { main } from "../../../core/src/index.ts";
import { loadSchemaMap } from "../../../core/src/map.ts";
import { faultsOf, MAP, missingSchemas } from "../lib/schemas-check.ts";
import { repositoryFiles } from "../lib/tree-files.ts";

await main(() => {
    const { values } = parseArgs({
        options: {
            root: { type: "string" },
        },
        allowPositionals: false,
    });
    const root = resolve(values.root ?? ".");
    const entries = loadSchemaMap(resolve(root, MAP)).schema;
    const files = repositoryFiles(root);
    const faults = [
        ...faultsOf(files, entries),
        ...missingSchemas(root, entries),
    ];
    for (const fault of faults) console.error(fault);
    if (faults.length > 0) process.exitCode = 1;
});
