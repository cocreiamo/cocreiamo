// metrics-report: the measures of the way of working, from the work records and git (see src/lib/metrics.ts).
import { existsSync, readFileSync, statSync } from "node:fs";
import { join, resolve } from "node:path";
import { parseArgs } from "node:util";

import { main } from "../../../core/src/index.ts";
import {
    appendSeries,
    render,
    report,
    securityTotals,
    seriesFaults,
} from "../lib/metrics.ts";
import { dayOf, isoDay } from "../../../core/src/work.ts";

await main(() => {
    const { values } = parseArgs({
        options: {
            root: {
                type: "string",
                default: process.env["MISE_PROJECT_ROOT"] || process.cwd(),
            },
            since: { type: "string" },
            until: { type: "string" },
            json: { type: "boolean", default: false },
            series: { type: "string" },
            security: { type: "string" },
            "check-series": { type: "string" },
            today: { type: "string" },
        },
    });
    for (const [flag, value] of [
        ["--since", values.since],
        ["--until", values.until],
        ["--today", values.today],
    ] as const)
        if (value !== undefined && dayOf(value) === null) {
            console.error(`metrics:report: ${flag} is a date yyyy-mm-dd`);
            process.exitCode = 2;
            return;
        }
    const root = resolve(values.root);
    const checked = values["check-series"];
    if (checked !== undefined) {
        const faults = seriesFaults(root, checked);
        for (const fault of faults)
            console.error(`metrics:series-check: ${fault}`);
        process.exitCode = faults.length > 0 ? 1 : 0;
        return;
    }
    const work = join(root, "work");
    if (!existsSync(work) || !statSync(work).isDirectory())
        throw new Error(`metrics:report: ${root} has no work/`);
    if (values.series !== undefined) {
        let security: string | null = null;
        if (values.security !== undefined) {
            try {
                security = readFileSync(values.security, "utf8");
                securityTotals(security);
            } catch (fault) {
                throw new Error(
                    `metrics:series: ${values.security}: ${(fault as Error).message}`,
                    { cause: fault },
                );
            }
        }
        const today = values.today ?? isoDay(new Date());
        for (const line of appendSeries(root, values.series, today, security))
            console.log(line);
        return;
    }
    const result = report(root, values.since ?? null, values.until ?? null);
    if (values.json) console.log(JSON.stringify(result, null, 2));
    else process.stdout.write(render(result.records, result.summary));
});
