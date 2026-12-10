// trace-tool: the backward trace of the requirements (see src/lib/trace.ts).
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { parseArgs } from "node:util";

import { main, testTitles } from "../../../core/src/index.ts";
import { run } from "../../../core/src/trace.ts";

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
            "check-tests": { type: "boolean", default: false },
            "pending-file": { type: "string", default: "tests/pending.toml" },
            strict: { type: "boolean", default: false },
        },
    });
    const root = resolve(values.root);
    const pending = new Set<string>();
    if (values["check-tests"])
        for (const m of readFileSync(
            resolve(root, values["pending-file"]),
            "utf8",
        ).matchAll(/"(test_\w+)"/g))
            pending.add(m[1] ?? "");
    process.exitCode = run(root, {
        ...(values["check-tests"]
            ? { tests: { titles: testTitles(root), pending } }
            : {}),
        strict: values.strict,
        modelDir: values.model,
        adrDir: values["adr-dir"],
        required: values["require-attributes"],
        riskDir: values["risk-dir"],
    });
});
