// `mise run pipeline:update-token-permissions`
import { main } from "../../../../shared/core/src/index.ts";
import { realContext, rootOf } from "../pipeline/context.ts";
import { updateTokenPermissions } from "../pipeline/update-token-permissions.ts";

await main(async () => {
    process.exitCode = await updateTokenPermissions(realContext(rootOf()));
});
