// `mise run pipeline:apps`
import { main } from "../../../../shared/core/src/index.ts";
import { realContext, rootOf } from "../pipeline/context.ts";
import { apps } from "../pipeline/apps.ts";

await main(async () => {
    process.exitCode = await apps(realContext(rootOf()));
});
