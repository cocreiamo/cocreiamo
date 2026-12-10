// `mise run pipeline:leak-check`
import { main } from "../../../../shared/core/src/index.ts";
import { realContext, rootOf } from "../pipeline/context.ts";
import { leakCheck } from "../pipeline/leak-check.ts";

await main(async () => {
    process.exitCode = await leakCheck(
        realContext(rootOf()),
        process.argv.slice(2),
    );
});
