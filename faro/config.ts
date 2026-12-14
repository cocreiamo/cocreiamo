// What the browser telemetry may send: an allowlist of metadata fields, never a filter of known leaks
// (requirement browserTelemetrySendsOnlyAllowedMetadata; principle
// shared/principles/content-ledger-and-logs-are-three-flows.md).
const LOCAL = "local";

export const RECEIVER = "https://faro.cocreiamo.com/collect";
export const receiverOrigin = new URL(RECEIVER).origin;

/** The share of sessions whose events are sent: every session, the site's traffic being small. */
export const SESSION_SAMPLING_RATE = 1;
/** The console is never captured: what a script prints may hold what a visitor typed. */
export const CAPTURE_CONSOLE = false;

export function parseEnvironment(text: unknown): string {
    const name = typeof text === "string" ? text.trim() : "";
    return /^[a-z][a-z0-9-]{0,31}$/.test(name) ? name : LOCAL;
}

export function sanitizeUrl<T>(value: T): T | string {
    if (typeof value !== "string") return value;
    const cut = value.search(/[?#]/);
    return cut === -1 ? value : value.slice(0, cut);
}

/** The path of a URL, without origin, query or fragment; undefined when it is no URL. */
export function pathOf(value: unknown): string | undefined {
    if (typeof value !== "string") return undefined;
    try {
        return new URL(value).pathname;
    } catch {
        return undefined;
    }
}

const WHOLE_URL = /^https?:\/\/\S+$/;
const IDENTIFIER = /^[A-Za-z0-9_.:-]{1,64}$/;
const NUMERIC = /^-?\d+(?:\.\d+)?$/;

type Fields = Record<string, unknown>;

const record = (value: unknown): Fields | undefined =>
    value !== null && typeof value === "object" && !Array.isArray(value)
        ? (value as Fields)
        : undefined;

const list = (value: unknown): unknown[] => (Array.isArray(value) ? value : []);

/** A value of an attribute: a number, a flag, an identifier, or a URL cut to origin and path. */
function scalar(value: unknown): string | number | boolean | undefined {
    if (typeof value === "number" || typeof value === "boolean") return value;
    if (typeof value !== "string") return undefined;
    if (WHOLE_URL.test(value)) {
        const url = new URL(value);
        return `${url.origin}${url.pathname}`;
    }
    return NUMERIC.test(value) || IDENTIFIER.test(value) ? value : undefined;
}

const identifier = (value: unknown): string | undefined =>
    typeof value === "string" && IDENTIFIER.test(value) ? value : undefined;

const integer = (value: unknown): number | undefined =>
    typeof value === "number" && Number.isFinite(value) ? value : undefined;

/** Keeps only the fields named in `shape`, each passed through its own rule; absent results are dropped. */
function pick(
    source: unknown,
    shape: Readonly<Record<string, (value: unknown) => unknown>>,
): Fields | undefined {
    const fields = record(source);
    if (fields === undefined) return undefined;
    const kept: Fields = {};
    for (const [name, rule] of Object.entries(shape)) {
        const value = rule(fields[name]);
        if (value !== undefined) kept[name] = value;
    }
    return kept;
}

function attributes(value: unknown): Fields | undefined {
    const fields = record(value);
    if (fields === undefined) return undefined;
    const kept: Fields = {};
    for (const [name, child] of Object.entries(fields)) {
        const clean = scalar(child);
        if (IDENTIFIER.test(name) && clean !== undefined) kept[name] = clean;
    }
    return kept;
}

/** The attributes of OpenTelemetry (key and typed value), kept by the same rule. */
function otlpAttributes(value: unknown): unknown[] {
    return list(value).flatMap((entry) => {
        const fields = record(entry);
        const key = identifier(fields?.["key"]);
        const typed = record(fields?.["value"]);
        if (key === undefined || typed === undefined) return [];
        for (const kind of [
            "stringValue",
            "intValue",
            "doubleValue",
            "boolValue",
        ]) {
            const clean = scalar(typed[kind]);
            if (clean !== undefined) return [{ key, value: { [kind]: clean } }];
        }
        return [];
    });
}

const trace = (value: unknown) =>
    pick(value, { trace_id: identifier, span_id: identifier });

const timestamp = (value: unknown): string | undefined =>
    typeof value === "string" && /^[0-9T:.+-]+Z?$/.test(value)
        ? value
        : undefined;

const frame = (value: unknown) =>
    pick(value, {
        filename: (name) => scalar(name),
        function: identifier,
        lineno: integer,
        colno: integer,
    });

const span = (value: unknown) =>
    pick(value, {
        traceId: identifier,
        spanId: identifier,
        parentSpanId: identifier,
        name: identifier,
        kind: integer,
        startTimeUnixNano: scalar,
        endTimeUnixNano: scalar,
        attributes: otlpAttributes,
        status: (status) => pick(status, { code: integer }),
    });

const PAYLOADS: Readonly<Record<string, (payload: unknown) => unknown>> = {
    // An error is sent by its type and where it was thrown; its message is free text and is not sent.
    exception: (payload) => {
        const kept = pick(payload, {
            type: identifier,
            timestamp,
            trace,
            stacktrace: (stack) =>
                pick(stack, { frames: (frames) => list(frames).map(frame) }),
        });
        return kept === undefined
            ? undefined
            : { ...kept, value: kept["type"] ?? "Error" };
    },
    measurement: (payload) =>
        pick(payload, {
            type: identifier,
            timestamp,
            trace,
            values: (values) => {
                const fields = record(values);
                if (fields === undefined) return undefined;
                return Object.fromEntries(
                    Object.entries(fields).filter(
                        ([name, v]) =>
                            IDENTIFIER.test(name) && integer(v) !== undefined,
                    ),
                );
            },
        }),
    event: (payload) =>
        pick(payload, {
            name: identifier,
            domain: identifier,
            timestamp,
            trace,
            attributes,
        }),
    trace: (payload) =>
        pick(payload, {
            resourceSpans: (resources) =>
                list(resources).map((resource) =>
                    pick(resource, {
                        resource: (r) =>
                            pick(r, { attributes: otlpAttributes }),
                        scopeSpans: (scopes) =>
                            list(scopes).map((scope) =>
                                pick(scope, {
                                    scope: (s) =>
                                        pick(s, {
                                            name: identifier,
                                            version: identifier,
                                        }),
                                    spans: (spans) => list(spans).map(span),
                                }),
                            ),
                    }),
                ),
        }),
};

const meta = (value: unknown) =>
    pick(value, {
        app: (app) =>
            pick(app, {
                name: identifier,
                namespace: identifier,
                version: identifier,
                environment: identifier,
            }),
        sdk: (sdk) => pick(sdk, { name: identifier, version: identifier }),
        session: (session) => pick(session, { id: identifier }),
        page: (page) => pick(page, { id: identifier, url: pathOf }),
        view: (view) => pick(view, { name: identifier }),
        browser: (browser) =>
            pick(browser, {
                name: identifier,
                version: identifier,
                os: identifier,
                mobile: (m) => (typeof m === "boolean" ? m : undefined),
            }),
    });

export interface FaroItem {
    readonly type: string;
    readonly payload: unknown;
    readonly meta: unknown;
}

/** The item as it may leave the browser, or null when its kind carries no allowed field (a log). */
export function allowed(item: FaroItem): FaroItem | null {
    const rule = PAYLOADS[item.type];
    const payload = rule?.(item.payload);
    if (payload === undefined) return null;
    return { type: item.type, payload, meta: meta(item.meta) ?? {} };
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
        sessionTracking: {
            enabled: true,
            persistent: false,
            samplingRate: SESSION_SAMPLING_RATE,
        },
        captureConsole: CAPTURE_CONSOLE,
        beforeSend: allowed,
    };
}
