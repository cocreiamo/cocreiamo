// `mise run audit:check-break-glass -- <records folder> [run url]`
import { parseArgs } from "node:util";

import { checkBreakGlass } from "../audit/break-glass.ts";
import { realContext, rootOf } from "../pipeline/context.ts";

const { positionals } = parseArgs({ allowPositionals: true });
const [records, run] = positionals;
if (records === undefined) {
    console.error(
        "usage: audit:check-break-glass -- <records folder> [run url]",
    );
    process.exitCode = 1;
} else {
    process.exitCode = await checkBreakGlass(realContext(rootOf()), {
        records,
        run: run ?? "a run of the daily check",
        hours: 24,
    });
}
