// `mise run pipeline:handover`
import { main } from "../../../../shared/core/src/index.ts";
import { realContext, rootOf } from "../pipeline/context.ts";
import { handover } from "../pipeline/handover.ts";

await main(async () => {
    process.exitCode = await handover(realContext(rootOf()));
});
