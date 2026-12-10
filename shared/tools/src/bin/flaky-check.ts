// flaky-check: the register of flaky tests (see src/lib/flaky.ts).
import { resolve } from "node:path";
import { parseArgs } from "node:util";

import { main } from "../../../core/src/index.ts";
import { run } from "../lib/flaky.ts";
import { dayOf, isoDay } from "../../../core/src/work.ts";

await main(() => {
    const { values } = parseArgs({
        options: {
            root: {
                type: "string",
                default: process.env["MISE_PROJECT_ROOT"] || process.cwd(),
            },
            register: { type: "string", default: "tests/flaky.toml" },
            today: { type: "string" },
        },
    });
    const today = dayOf(values.today ?? isoDay(new Date()));
    if (today === null) throw new Error("--today is not a date yyyy-mm-dd");
    process.exitCode = run(resolve(values.root), values.register, today);
});
