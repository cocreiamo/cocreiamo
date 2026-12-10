// `mise run pipeline:check-heartbeat-handover`
import { main } from "../../../../shared/core/src/index.ts";
import { realContext, rootOf } from "../pipeline/context.ts";
import { heartbeatHandover } from "../pipeline/heartbeat-handover.ts";

await main(async () => {
    process.exitCode = await heartbeatHandover(realContext(rootOf()));
});
