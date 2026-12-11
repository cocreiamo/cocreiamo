// Hands the addresses of the heartbeats of the scheduled workflows to the Environment `updates`, as the one
// secret HEARTBEAT_URLS; no value is printed or written.
//
// Run by the maintainer after the unit monitoring/ is applied by hand (GAP-008): the addresses are in its
// encrypted state and go to `gh` through its input, never through an argument or a file.
import { type Context, finish, refuse } from "./context.ts";
import { credentials, signIn } from "./lib.ts";

const ADDRESS = /^https:\/\/hc-ping\.com\/[0-9a-f-]+$/;

/** The object of name to address, when it holds at least one address and every one is the service's. */
export function addressesOf(output: string): Record<string, string> | null {
    let parsed: unknown;
    try {
        parsed = JSON.parse(output);
    } catch {
        return null;
    }
    if (typeof parsed !== "object" || parsed === null) return null;
    const entries = Object.entries(parsed as Record<string, unknown>);
    if (
        entries.length === 0 ||
        !entries.every(([, v]) => typeof v === "string" && ADDRESS.test(v))
    )
        return null;
    return Object.fromEntries(entries) as Record<string, string>;
}

export function heartbeatHandover(context: Context): Promise<number> {
    return finish(context, () => {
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
                "-json",
                "workflow_ping_urls",
            ],
            { cwd: `${context.root}/monitoring` },
        );
        const urls = read.status === 0 ? addressesOf(read.stdout) : null;
        if (urls === null)
            refuse(
                1,
                "the heartbeats have no addresses yet: nothing is handed over",
            );
        const repository =
            context.env["GITHUB_REPOSITORY"] ?? "cocreiamo/cocreiamo";
        const sent = context.exec(
            "gh",
            [
                "secret",
                "set",
                "HEARTBEAT_URLS",
                "--repo",
                repository,
                "--env",
                "updates",
            ],
            { input: JSON.stringify(urls) },
        );
        if (sent.status !== 0)
            refuse(1, "HEARTBEAT_URLS could not be handed to updates");
        context.out("the addresses of the heartbeats were handed to updates");
    });
}
