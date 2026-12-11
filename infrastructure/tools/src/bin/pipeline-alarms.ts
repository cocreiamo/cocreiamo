// `mise run pipeline:fetch-alarms -- <evidence file>`
import { main } from "../../../../shared/core/src/index.ts";
import { alarms } from "../pipeline/alarms.ts";
import { realContext, rootOf } from "../pipeline/context.ts";

await main(async () => {
    process.exitCode = await alarms(
        realContext(rootOf()),
        process.argv.slice(2),
    );
});
