// `mise run pipeline:heartbeat`
import { main } from "../../../../shared/core/src/index.ts";
import { realContext, rootOf } from "../pipeline/context.ts";
import { heartbeat } from "../pipeline/heartbeat.ts";

await main(async () => {
    process.exitCode = await heartbeat(realContext(rootOf()));
});
