// language-tool: the language of requirement text (see src/lib/language.ts).
import { resolve } from "node:path";
import { parseArgs } from "node:util";

import { main } from "../../../core/src/index.ts";
import { run } from "../lib/language.ts";

await main(() => {
    const { values } = parseArgs({
        options: {
            root: {
                type: "string",
                default: process.env["MISE_PROJECT_ROOT"] || process.cwd(),
            },
            model: { type: "string", default: "requirements" },
            allow: { type: "string" },
        },
    });
    process.exitCode = run(resolve(values.root), values.model, values.allow);
});
