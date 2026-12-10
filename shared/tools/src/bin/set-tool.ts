// set-tool: the checks of the requirements as a set (see src/lib/set-tool.ts).
//   set-tool.ts check    [--root DIR] [--model DIR] [--decision-dir DIR] [--base REF]
//   set-tool.ts generate [--root DIR] [--model DIR] [--decision ID]
import { writeFileSync } from "node:fs";
import { resolve } from "node:path";
import { parseArgs } from "node:util";

import { main } from "../../../core/src/index.ts";
import { runCheck, runGenerate } from "../lib/set-tool.ts";

await main(() => {
    const { values, positionals } = parseArgs({
        allowPositionals: true,
        options: {
            root: {
                type: "string",
                default: process.env["MISE_PROJECT_ROOT"] || process.cwd(),
            },
            model: { type: "string", default: "requirements" },
            "decision-dir": {
                type: "string",
                default: "../architecture/decisions",
            },
            base: { type: "string" },
            decision: { type: "string" },
        },
    });
    const root = resolve(values.root);
    const [command] = positionals;
    if (command === "generate")
        process.exitCode = runGenerate(
            root,
            values.model,
            values.decision ?? null,
            (path, text) => writeFileSync(path, text),
        );
    else if (command === "check")
        process.exitCode = runCheck(
            root,
            values.model,
            resolve(root, values["decision-dir"]),
            values.base ?? null,
        );
    else throw new Error("usage: set-tool.ts check|generate [options]");
});
