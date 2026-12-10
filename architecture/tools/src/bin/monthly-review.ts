// `mise run review:generate [--today yyyy-mm-dd] [--dry-run]`
import { parseArgs } from "node:util";
import { resolve } from "node:path";

import { capture, main } from "../../../../shared/core/src/index.ts";
import { run } from "../run-review.ts";

await main(() => {
    const { values } = parseArgs({
        options: {
            root: { type: "string" },
            today: { type: "string" },
            "dry-run": { type: "boolean", default: false },
        },
    });
    const root =
        values.root ??
        capture("git", ["rev-parse", "--show-toplevel"], {
            cwd: resolve("."),
        }).trim();
    const today = values.today ?? new Date().toISOString().slice(0, 10);
    console.log(run(resolve(root), today, values["dry-run"]));
});
