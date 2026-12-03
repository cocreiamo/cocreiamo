const LOCAL = "local";

export const RECEIVER = "https://faro.cocreiamo.com/collect";
export const receiverOrigin = new URL(RECEIVER).origin;

export function parseEnvironment(text) {
    const name = typeof text === "string" ? text.trim() : "";
    return /^[a-z][a-z0-9-]{0,31}$/.test(name) ? name : LOCAL;
}

export function sanitizeUrl(value) {
    if (typeof value !== "string") return value;
    const cut = value.search(/[?#]/);
    return cut === -1 ? value : value.slice(0, cut);
}

const WHOLE_URL = /^https?:\/\/\S*$/;

function clean(value) {
    return WHOLE_URL.test(value) ? sanitizeUrl(value) : value;
}

function scrub(node) {
    if (Array.isArray(node)) {
        for (const child of node) scrub(child);
        return;
    }
    if (node === null || typeof node !== "object") return;
    for (const [name, child] of Object.entries(node)) {
        if (typeof child === "string") node[name] = clean(child);
        else scrub(child);
    }
}

export function buildConfig({ app, namespace, version, environment }) {
    return {
        url: RECEIVER,
        app: {
            name: app,
            ...(namespace ? { namespace } : {}),
            version,
            environment: parseEnvironment(environment),
        },
        sessionTracking: { enabled: true, persistent: false, samplingRate: 1 },
        beforeSend(item) {
            if (item.meta?.page?.url)
                item.meta.page.url = sanitizeUrl(item.meta.page.url);
            scrub(item.payload);
            return item;
        },
    };
}
