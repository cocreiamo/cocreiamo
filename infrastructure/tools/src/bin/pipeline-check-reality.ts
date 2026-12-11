// `mise run pipeline:check-reality`
import { main } from "../../../../shared/core/src/index.ts";
import { realContext, rootOf } from "../pipeline/context.ts";
import { reality } from "../pipeline/reality.ts";

await main(async () => {
    process.exitCode = await reality(realContext(rootOf()));
});
