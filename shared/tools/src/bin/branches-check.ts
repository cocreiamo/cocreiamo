// `mise run branches:check [-- --root DIR --today YYYY-MM-DD]`
// Reports every work branch of the remote whose last commit is older than the limit of
// workBranchesAreShortLived; it reports and never deletes.
import { parseArgs } from "node:util";

import { main } from "../../../core/src/index.ts";
import { runBranchesCheck, todayLocal } from "../lib/branches-check.ts";

await main(() => {
    const { values } = parseArgs({
        options: {
            root: { type: "string", default: "." },
            today: { type: "string" },
        },
    });
    const today = values.today ?? todayLocal();
    if (!/^\d{4}-\d{2}-\d{2}$/.test(today))
        throw new Error(`--today ${today}: not a day as YYYY-MM-DD`);
    process.exitCode = runBranchesCheck(values.root, today);
});
