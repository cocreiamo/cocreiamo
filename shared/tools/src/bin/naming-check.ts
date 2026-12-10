// `mise run naming:check`: naming_check.py [--root DIR] [--register FILE] [--live] [--org NAME] [--report]
import { resolve } from "node:path";
import { parseArgs } from "node:util";

import { main } from "../../../core/src/index.ts";
import { checkRepository } from "../lib/naming-check.ts";

const SHARED = resolve(import.meta.dirname, "../../..");

await main(() => {
    const { values } = parseArgs({
        options: {
            root: { type: "string" },
            register: { type: "string" },
            live: { type: "boolean" },
            org: { type: "string" },
            report: { type: "boolean" },
        },
        allowPositionals: false,
    });
    const report = checkRepository(
        resolve(values.root ?? process.env["MISE_PROJECT_ROOT"] ?? "."),
        resolve(values.register ?? `${SHARED}/standards/naming.toml`),
        values.live ?? false,
        values.org ?? "cocreiamo",
    );
    for (const fault of report.faults) console.log(`naming: ${fault}`);
    for (const note of report.notes) console.error(`naming: note: ${note}`);
    if (values.report === true) {
        console.log("class\towner\tmembers\tlegacy\tmismatches");
        for (const [name, count] of Object.entries(report.counts))
            console.log(
                `${name}\t${report.classes[name]?.owner ?? ""}\t${String(count.members)}\t${String(count.legacy)}\t${String(count.faults)}`,
            );
    }
    if (report.faults.length > 0) {
        console.error(`naming: ${String(report.faults.length)} faults`);
        process.exitCode = 1;
        return;
    }
    console.error(
        `naming: ok, ${String(Object.keys(report.classes).length)} classes`,
    );
});
