// The configuration of the status page of a site, sent after each publication to the one monitor
// (services/status) with a token of the run; the boundary is the contract in contracts/.
import { parse } from "smol-toml";

export const STATUS_ORIGIN = "https://status.cocreiamo.com";
/** The audience the monitor accepts in the token of the run. */
export const STATUS_AUDIENCE = STATUS_ORIGIN;

/** Where the runner hands out the token of the job: the two variables a job with `id-token: write` gets. */
export interface TokenSource {
    readonly url: string;
    readonly token: string;
}

type Fetch = (url: string, init: { method: string; headers: Record<string, string>; body?: string }) => Promise<Response>;

/** The configuration of `status.toml`, or the empty one (the defaults of the monitor) when the site has none. */
export function statusConfiguration(text: string | null, file: string): Record<string, unknown> {
    if (text === null) return {};
    try {
        return parse(text);
    } catch (error) {
        throw new Error(`${file}: ${error instanceof Error ? error.message : String(error)}`, { cause: error });
    }
}

/** The token of the run for the monitor's audience. */
export async function runToken(source: TokenSource, fetch: Fetch): Promise<string> {
    const url = new URL(source.url);
    url.searchParams.set("audience", STATUS_AUDIENCE);
    const answer = await fetch(url.toString(), { method: "GET", headers: { Authorization: `bearer ${source.token}` } });
    if (!answer.ok) throw new Error(`the token of the run was refused: ${answer.status}`);
    const value = ((await answer.json()) as { value?: unknown }).value;
    if (typeof value !== "string" || value === "") throw new Error("the token of the run came back empty");
    return value;
}

/** Send the configuration; any answer but a success fails, with what the monitor said. */
export async function sendStatus(
    configuration: Record<string, unknown>,
    token: string,
    fetch: Fetch,
    origin = STATUS_ORIGIN,
): Promise<void> {
    const answer = await fetch(`${origin}/config`, {
        method: "POST",
        headers: { Authorization: `Bearer ${token}`, "Content-Type": "application/json" },
        body: JSON.stringify(configuration),
    });
    if (!answer.ok) throw new Error(`the monitor refused the configuration: ${answer.status} ${await answer.text()}`);
}
