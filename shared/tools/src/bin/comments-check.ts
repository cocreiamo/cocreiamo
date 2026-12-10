// `mise run comments:check`: comments_check.py [--root DIR]
import { resolve } from "node:path";
import { parseArgs } from "node:util";

import { main } from "../../../core/src/index.ts";
import { checkRepository } from "../lib/comments-check.ts";

await main(() => {
    const { values } = parseArgs({
        options: { root: { type: "string" } },
        allowPositionals: false,
    });
    const root = resolve(
        values.root ?? process.env["MISE_PROJECT_ROOT"] ?? ".",
    );
    const { faults, read } = checkRepository(root);
    for (const fault of faults) console.log(`comments: ${fault}`);
    if (faults.length > 0) {
        console.error(
            `comments: ${String(faults.length)} faults in ${String(read)} files`,
        );
        process.exitCode = 1;
        return;
    }
    console.error(`comments: ok, ${String(read)} files read`);
});
