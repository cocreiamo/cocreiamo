// workflow-guards: the guard checks of the GitHub workflows (see src/lib/workflow-guards.ts).
import { parseArgs } from "node:util";

import { main } from "../../../core/src/index.ts";
import { checkDirectory } from "../lib/workflow-guards.ts";

await main(() => {
    const { values } = parseArgs({
        options: { root: { type: "string", default: "." } },
    });
    const faults = checkDirectory(values.root);
    for (const fault of faults) console.error(fault);
    if (faults.length > 0) process.exitCode = 1;
});
