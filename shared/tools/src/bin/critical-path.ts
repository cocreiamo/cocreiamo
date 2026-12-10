// `mise run ci:check-critical-path [-- --workflow ci.yml --branch main --runs 10 --budget SECONDS]`
// The median critical path of the last successful runs of the check workflow on the default branch,
// compared with the budget of the requirement; fails when it is above.
import { parseArgs } from "node:util";

import { main } from "../../../core/src/index.ts";
import { BUDGET_SECONDS, pathFaults, readRuns } from "../lib/critical-path.ts";

await main(() => {
    const { values } = parseArgs({
        options: {
            workflow: { type: "string", default: "ci.yml" },
            branch: { type: "string", default: "main" },
            runs: { type: "string", default: "10" },
            budget: { type: "string", default: String(BUDGET_SECONDS) },
        },
    });
    const faults = pathFaults(
        readRuns(values.workflow, values.branch, Number(values.runs)),
        Number(values.budget),
    );
    for (const fault of faults) console.error(fault);
    if (faults.length > 0) process.exitCode = 1;
});
