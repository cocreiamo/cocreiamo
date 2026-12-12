// A scheduled workflow tells its heartbeat at the end of a run that went well (requirement
// everyScheduledWorkflowTellsAHeartbeat). HEARTBEAT_URLS is a JSON object of the Environment `updates` that
// gives each workflow its address; the checks are declared in infrastructure/monitoring/. The address is
// never printed.

/** The only address the heartbeat calls: the service's, over https, with a plain identifier. */
export const ADDRESS = /^https:\/\/hc-ping\.com\/[0-9a-f-]+$/;

const ATTEMPTS = 4;

/**
 * The address of `check` in the object the secret holds: null while there is none (the secret is empty, or the
 * check is not in the object yet, because the unit monitoring/ is applied by hand); throws on one that is
 * not the service's, which is a mistake and not a wait.
 */
export function addressOf(
    urls: string | undefined,
    check: string,
): string | null {
    if (urls === undefined || urls.trim() === "") return null;
    let parsed: unknown;
    try {
        parsed = JSON.parse(urls);
    } catch {
        throw new Error("the secret of the heartbeats is not a JSON object");
    }
    if (typeof parsed !== "object" || parsed === null || Array.isArray(parsed))
        throw new Error("the secret of the heartbeats is not a JSON object");
    const found = (parsed as Record<string, unknown>)[check];
    if (found === undefined) return null;
    if (typeof found !== "string" || !ADDRESS.test(found))
        throw new Error(
            `the heartbeat of ${check} has an address that is not the service's`,
        );
    return found;
}

/** Calls the address, up to four times, and says "told"; says "skipped" while there is no address; throws when none answered well. */
export async function ping(
    urls: string | undefined,
    check: string,
    call: typeof fetch = fetch,
): Promise<"told" | "skipped"> {
    const address = addressOf(urls, check);
    if (address === null) return "skipped";
    let last = "no answer";
    for (let attempt = 1; attempt <= ATTEMPTS; attempt++) {
        try {
            const answer = await call(address, {
                signal: AbortSignal.timeout(10_000),
            });
            if (answer.ok) return "told";
            last = `status ${String(answer.status)}`;
        } catch {
            last = "no answer";
        }
    }
    throw new Error(`the heartbeat of ${check} could not be told (${last})`);
}
