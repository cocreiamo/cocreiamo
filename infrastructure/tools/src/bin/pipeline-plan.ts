// `mise run pipeline:plan`
import { main } from "../../../../shared/core/src/index.ts";
import { realContext, rootOf } from "../pipeline/context.ts";
import { plan } from "../pipeline/plan.ts";

await main(async () => {
    process.exitCode = await plan(realContext(rootOf()), process.argv.slice(2));
});
