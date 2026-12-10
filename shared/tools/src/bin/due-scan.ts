// due-scan: the dates written in files become work records (see src/lib/due.ts).
import { writeFileSync } from "node:fs";
import { join, resolve } from "node:path";
import { parseArgs } from "node:util";

import { main } from "../../../core/src/index.ts";
import { loadConfig, registerFaults, scan } from "../lib/due.ts";
import { dayOf, isoDay } from "../../../core/src/work.ts";

await main(() => {
    const { values } = parseArgs({
        options: {
            root: {
                type: "string",
                default: process.env["MISE_PROJECT_ROOT"] || process.cwd(),
            },
            config: { type: "string", default: "due.toml" },
            today: { type: "string" },
            "dry-run": { type: "boolean", default: false },
        },
    });
    const today = dayOf(values.today ?? isoDay(new Date()));
    if (today === null) throw new Error("--today is not a date yyyy-mm-dd");
    const root = resolve(values.root);
    let config;
    try {
        config = loadConfig(root, values.config);
    } catch (error) {
        throw new Error(
            `due:scan: ${values.config}: ${(error as Error).message}`,
            { cause: error },
        );
    }
    const faults = registerFaults(root, config);
    if (faults.length > 0) {
        for (const fault of faults) console.error(`due:scan: ${fault}`);
        process.exitCode = 1;
        return;
    }
    for (const [stem, content] of scan(root, config, today)) {
        if (!values["dry-run"])
            writeFileSync(join(root, "work", `${stem}.md`), content);
        console.log(
            `${values["dry-run"] ? "would create" : "created"} work/${stem}.md`,
        );
    }
});
