// view-tool: a Markdown view of the requirements (see src/lib/view.ts).
import { resolve } from "node:path";
import { parseArgs } from "node:util";

import { main } from "../../../core/src/index.ts";
import { ITEMS, run, type Item } from "../lib/view.ts";

await main(() => {
    const { values } = parseArgs({
        options: {
            root: {
                type: "string",
                default: process.env["MISE_PROJECT_ROOT"] || process.cwd(),
            },
            model: { type: "string", default: "requirements" },
            item: { type: "string", default: "syrs" },
            "stakeholder-dir": { type: "string", default: "model/stakeholder" },
            title: { type: "string" },
            output: { type: "string" },
        },
    });
    if (!(values.item in ITEMS))
        throw new Error(`--item is one of ${Object.keys(ITEMS).join(", ")}`);
    process.exitCode = run(
        resolve(values.root),
        values.model,
        values.item as Item,
        values["stakeholder-dir"],
        values.title,
        values.output,
    );
});
