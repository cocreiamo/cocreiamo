// `mise run pipeline:apply`
import { main } from "../../../../shared/core/src/index.ts";
import { realContext, rootOf } from "../pipeline/context.ts";
import { apply } from "../pipeline/apply.ts";

await main(async () => {
    process.exitCode = await apply(realContext(rootOf()));
});
