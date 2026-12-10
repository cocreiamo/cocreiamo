const LOCAL = "local";

export const RECEIVER = "https://faro.cocreiamo.com/collect";
export const receiverOrigin = new URL(RECEIVER).origin;

export function parseEnvironment(text: unknown): string {
    const name = typeof text === "string" ? text.trim() : "";
    return /^[a-z][a-z0-9-]{0,31}$/.test(name) ? name : LOCAL;
}

export function sanitizeUrl<T>(value: T): T | string {
    if (typeof value !== "string") return value;
    const cut = value.search(/[?#]/);
    return cut === -1 ? value : value.slice(0, cut);
}

const WHOLE_URL = /^https?:\/\/\S*$/;

function clean(value: string): string {
    return WHOLE_URL.test(value) ? sanitizeUrl(value) : value;
}

function scrub(node: unknown): void {
    if (Array.isArray(node)) {
        for (const child of node) scrub(child);
        return;
    }
    if (node === null || typeof node !== "object") return;
    const record = node as Record<string, unknown>;
    for (const [name, child] of Object.entries(record)) {
        if (typeof child === "string") record[name] = clean(child);
        else scrub(child);
    }
}

export interface FaroItem {
    meta?: { page?: { url?: string } };
    // The payload of an item is whatever the instrumentation wrote: it is read as data, never typed further.
    // oxlint-disable-next-line typescript/no-explicit-any
    payload?: any;
}

export function buildConfig({
    app,
    namespace,
    version,
    environment,
}: {
    app: string;
    namespace?: string | undefined;
    version: string;
    environment?: unknown;
}) {
    return {
        url: RECEIVER,
        app: {
            name: app,
            ...(namespace ? { namespace } : {}),
            version,
            environment: parseEnvironment(environment),
        },
        sessionTracking: { enabled: true, persistent: false, samplingRate: 1 },
        beforeSend(item: FaroItem): FaroItem {
            if (item.meta?.page?.url)
                item.meta.page.url = String(sanitizeUrl(item.meta.page.url));
            scrub(item.payload);
            return item;
        },
    };
}
