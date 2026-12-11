// `mise run //:heartbeat:post -- <workflow name>`: tells the heartbeat of a scheduled workflow that its run ended well (HEARTBEAT_URLS).
import { main, secretsOf } from "../../../../shared/core/src/index.ts";

import { ping } from "../heartbeat.ts";

await main(async () => {
    const check = process.argv[2];
    if (check === undefined || check === "")
        throw new Error(
            "heartbeat-ping: the name of the workflow is the argument",
        );
    const [secret] = secretsOf("heartbeat");
    const told = await ping(process.env[secret], check);
    console.log(
        told === "told"
            ? `the heartbeat of ${check} was told`
            : `::warning::the heartbeat of ${check} has no address yet (the unit monitoring/ is not applied): nothing is told`,
    );
});
