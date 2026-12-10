// `mise run audit:check-break-glass -- <records directory> [<run url>]`
import { mkdirSync, writeFileSync } from "node:fs";
import { dirname } from "node:path";

import { main } from "../../../../shared/core/src/index.ts";
import { checkBreakGlass } from "../audit/break-glass.ts";
import { realContext, rootOf } from "../pipeline/context.ts";

await main(async () => {
    const [records, run] = process.argv.slice(2);
    if (records === undefined || records === "")
        throw new Error(
            "audit-check-break-glass: the directory of the records is the argument",
        );
    process.exitCode = await checkBreakGlass(
        realContext(rootOf()),
        records,
        run ?? "a run of the daily check",
        (path, text) => {
            mkdirSync(dirname(path), { recursive: true });
            writeFileSync(path, text);
        },
    );
});
