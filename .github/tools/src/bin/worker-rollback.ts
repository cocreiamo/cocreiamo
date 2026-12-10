// `mise run //:worker:rollback -- <worker>`: puts the Worker back to the version before the deploy.
import { main, stream } from "../../../../shared/core/src/index.ts";

import { parseWorker, rollbackMessage, rollbackNotice } from "../worker.ts";
import { platform } from "../generated/workers.ts";

await main(() => {
    const worker = parseWorker(process.argv[2]);
    console.log(rollbackNotice(worker));
    stream(
        "npx",
        ["wrangler", "rollback", "--yes", "--message", rollbackMessage],
        { cwd: platform.workers[worker].folder },
    );
});
