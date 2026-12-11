// `mise run pipeline:check-scope`
import { main } from "../../../../shared/core/src/index.ts";
import { realContext, rootOf } from "../pipeline/context.ts";
import { scope } from "../pipeline/scope.ts";

await main(async () => {
    process.exitCode = await scope(realContext(rootOf()));
});
