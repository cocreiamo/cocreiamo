// trace-tool: the backward trace of the requirements (see src/lib/trace.ts).
import { resolve } from "node:path";
import { parseArgs } from "node:util";

import { main } from "../../../core/src/index.ts";
import { run } from "../lib/trace.ts";

await main(() => {
    const { values } = parseArgs({
        options: {
            root: {
                type: "string",
                default: process.env["MISE_PROJECT_ROOT"] || process.cwd(),
            },
            model: { type: "string", default: "requirements" },
            "adr-dir": { type: "string", default: "docs/adr" },
            "require-attributes": { type: "boolean", default: false },
            "risk-dir": { type: "string", default: "risks" },
            strict: { type: "boolean", default: false },
        },
    });
    process.exitCode = run(resolve(values.root), {
        strict: values.strict,
        modelDir: values.model,
        adrDir: values["adr-dir"],
        required: values["require-attributes"],
        riskDir: values["risk-dir"],
    });
});
