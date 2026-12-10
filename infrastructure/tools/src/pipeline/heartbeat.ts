// Tells the heartbeat that the drift check has run to the end (ADR-0010).
//
// The address to call is in the encrypted state of the unit monitoring/. It is read and used here and is never printed.
import { join } from "node:path";

import { type Context, finish, refuse } from "./context.ts";
import { credentials, signIn } from "./lib.ts";

/** The only address the heartbeat calls: the service's, over https, with a plain identifier. */
export const ADDRESS = /^https:\/\/hc-ping\.com\/[0-9a-f-]+$/;

const ATTEMPTS = 4;

export function heartbeat(context: Context): Promise<number> {
    return finish(context, async () => {
        const directory = join(context.root, "monitoring");
        signIn(context);
        credentials(context, "plan");
        const read = context.exec(
            "terragrunt",
            [
                "run",
                "--non-interactive",
                "--log-level",
                "error",
                "--",
                "output",
                "-raw",
                "drift_ping_url",
            ],
            { cwd: directory },
        );
        const url = read.status === 0 ? read.stdout.replace(/\n+$/, "") : "";
        if (!ADDRESS.test(url))
            refuse(1, "the heartbeat has no address yet: nothing is told");
        let last = "no answer";
        for (let attempt = 1; attempt <= ATTEMPTS; attempt++) {
            try {
                const answer = await context.fetch(url, {
                    signal: AbortSignal.timeout(10_000),
                });
                if (answer.ok) {
                    context.out("the heartbeat was told");
                    return 0;
                }
                last = `status ${String(answer.status)}`;
            } catch {
                last = "no answer";
            }
        }
        refuse(1, `the heartbeat could not be told (${last})`);
    });
}
