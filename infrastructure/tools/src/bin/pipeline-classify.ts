// `mise run pipeline:classify`
import { main } from "../../../../shared/core/src/index.ts";
import { realContext, rootOf } from "../pipeline/context.ts";
import { classifyMain } from "../pipeline/classify.ts";

await main(async () => {
    process.exitCode = await classifyMain(
        realContext(rootOf()),
        process.argv.slice(2),
    );
});
