// `mise run pipeline:drift-report`
import { main } from "../../../../shared/core/src/index.ts";
import { realContext, rootOf } from "../pipeline/context.ts";
import { driftReport } from "../pipeline/drift-report.ts";

await main(async () => {
    process.exitCode = await driftReport(
        realContext(rootOf()),
        process.argv.slice(2),
    );
});
