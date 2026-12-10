import { readFileSync } from "node:fs";

import { main } from "../../../core/src/command.ts";
import { adapt } from "../lib/hook-adapter.ts";

await main(() => {
    const verdict = adapt(readFileSync(0, "utf8"));
    if (verdict.status !== 0) {
        console.error(verdict.message);
        process.exitCode = verdict.status;
    }
});
