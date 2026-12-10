// `mise run schemas:check`: schemas_check.py [--root DIR] [--no-validate]
import { resolve } from "node:path";
import { parseArgs } from "node:util";

import { main } from "../../../core/src/index.ts";
import { loadSchemaMap } from "../../../core/src/map.ts";
import {
    faultsOf,
    governedBy,
    MAP,
    missingSchemas,
    validate,
} from "../lib/schemas-check.ts";
import { repositoryFiles } from "../lib/tree-files.ts";

await main(() => {
    const { values } = parseArgs({
        options: {
            root: { type: "string" },
            "no-validate": { type: "boolean" },
        },
        allowPositionals: false,
    });
    const root = resolve(values.root ?? ".");
    const entries = loadSchemaMap(resolve(root, MAP)).schema;
    const files = repositoryFiles(root);
    let faults = [
        ...faultsOf(files, entries),
        ...missingSchemas(root, entries),
    ];
    if (faults.length === 0 && values["no-validate"] !== true)
        faults = validate(root, governedBy(files, entries).mapping);
    for (const fault of faults) console.error(fault);
    if (faults.length > 0) process.exitCode = 1;
});
