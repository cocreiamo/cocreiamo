// `mise run //:heartbeat:post -- <workflow name>`: tells the heartbeat of a scheduled workflow that its run ended well (HEARTBEAT_URLS).
import { main, requireEnv } from "../../../../shared/core/src/index.ts";

import { ping } from "../heartbeat.ts";

await main(async () => {
    const check = process.argv[2];
    if (check === undefined || check === "")
        throw new Error(
            "heartbeat-ping: the name of the workflow is the argument",
        );
    await ping(requireEnv(["HEARTBEAT_URLS"] as const).HEARTBEAT_URLS, check);
    console.log(`the heartbeat of ${check} was told`);
});
