// A scheduled workflow tells its heartbeat at the end of a run that went well (requirement
// everyScheduledWorkflowTellsAHeartbeat). HEARTBEAT_URLS is a JSON object of the Environment `updates` that
// gives each workflow its address; the checks are declared in infrastructure/monitoring/. The address is
// never printed.

/** The only address the heartbeat calls: the service's, over https, with a plain identifier. */
export const ADDRESS = /^https:\/\/hc-ping\.com\/[0-9a-f-]+$/;

const ATTEMPTS = 4;

/** The address of `check` in the object the secret holds, or null when there is none that is the service's. */
export function addressOf(urls: string, check: string): string | null {
    let parsed: unknown;
    try {
        parsed = JSON.parse(urls);
    } catch {
        return null;
    }
    if (typeof parsed !== "object" || parsed === null) return null;
    const found = (parsed as Record<string, unknown>)[check];
    return typeof found === "string" && ADDRESS.test(found) ? found : null;
}

/** Calls the address, up to four times; throws without it when none answered well. */
export async function ping(
    urls: string,
    check: string,
    call: typeof fetch = fetch,
): Promise<void> {
    const address = addressOf(urls, check);
    if (address === null)
        throw new Error(
            `the heartbeat of ${check} has no address yet: nothing is told`,
        );
    let last = "no answer";
    for (let attempt = 1; attempt <= ATTEMPTS; attempt++) {
        try {
            const answer = await call(address, {
                signal: AbortSignal.timeout(10_000),
            });
            if (answer.ok) return;
            last = `status ${String(answer.status)}`;
        } catch {
            last = "no answer";
        }
    }
    throw new Error(`the heartbeat of ${check} could not be told (${last})`);
}
