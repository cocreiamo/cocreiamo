// `mise run pipeline:drift-report -- [--alarms] <evidence file> <run url>`
import { main } from "../../../../shared/core/src/index.ts";
import { realContext, rootOf } from "../pipeline/context.ts";
import { ALARMS, DRIFT, driftReport } from "../pipeline/drift-report.ts";

await main(async () => {
    const args = process.argv.slice(2);
    const alarms = args[0] === "--alarms";
    process.exitCode = await driftReport(
        realContext(rootOf()),
        alarms ? args.slice(1) : args,
        alarms ? ALARMS : DRIFT,
    );
});
