// `mise run //:worker:smoke -- <worker>`: asks the deployed Worker what it should answer; fails when it does not.
import { main } from "../../../../shared/core/src/index.ts";

import { askOverTheNetwork, parseWorker, smoke } from "../worker.ts";

const sleep = (ms: number): Promise<void> =>
    new Promise((done) => setTimeout(done, ms));

await main(async () => {
    const worker = parseWorker(process.argv[2]);
    if (!(await smoke(worker, askOverTheNetwork, sleep, console.log)))
        process.exitCode = 1;
});
