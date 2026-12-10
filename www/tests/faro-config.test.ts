import assert from "node:assert/strict";
import test from "node:test";

import {
    allowed,
    buildConfig,
    CAPTURE_CONSOLE,
    type FaroItem,
    pathOf,
    SESSION_SAMPLING_RATE,
    parseEnvironment,
    RECEIVER,
    receiverOrigin,
} from "../faro/config.ts";

const build = (extra = {}) =>
    buildConfig({
        app: "shop",
        version: "0.0.7",
        environment: "dev",
        ...extra,
    });

test("the receiver is the platform one by default", () => {
    assert.equal(RECEIVER, "https://faro.cocreiamo.com/collect");
    assert.equal(build().url, RECEIVER);
    assert.equal(receiverOrigin, "https://faro.cocreiamo.com");
});

test("the environment is the one the page is given", () => {
    assert.equal(
        build({ environment: "production" }).app.environment,
        "production",
    );
});

test("an environment nobody gave is local", () => {
    assert.equal(build({ environment: undefined }).app.environment, "local");
    assert.equal(parseEnvironment(undefined), "local");
    assert.equal(parseEnvironment("<html>not found</html>"), "local");
    assert.equal(parseEnvironment(""), "local");
});

test("the environment text is trimmed and lower-cased names only", () => {
    assert.equal(parseEnvironment("staging\n"), "staging");
    assert.equal(parseEnvironment("Bad Name"), "local");
});

test("app name and version come from the build", () => {
    const faro = build();
    assert.equal(faro.app.name, "shop");
    assert.equal(faro.app.version, "0.0.7");
});

test("the namespace is part of the identity when the app has one", () => {
    const faro = build({ app: "www", namespace: "a-client" });
    assert.equal(faro.app.namespace, "a-client");
    assert.equal(faro.app.name, "www");
});

test("an app without a namespace sends none", () => {
    assert.equal("namespace" in build().app, false);
});

test("the session sampling is declared, and no storage outlives the tab", () => {
    const faro = build();
    assert.equal(faro.sessionTracking.samplingRate, SESSION_SAMPLING_RATE);
    assert.ok(SESSION_SAMPLING_RATE > 0 && SESSION_SAMPLING_RATE <= 1);
    assert.equal("user" in faro, false);
    assert.equal(faro.sessionTracking.persistent, false);
});

test("the console is not captured", () => {
    assert.equal(CAPTURE_CONSOLE, false);
    assert.equal(build().captureConsole, false);
});

test("the page is sent as its path, without origin, query or fragment", () => {
    assert.equal(pathOf("https://example.com/a/b?email=x%40y.z#frag"), "/a/b");
    assert.equal(pathOf("not a url"), undefined);
});

// ---- browserTelemetrySendsOnlyAllowedMetadata -------------------------------------------------

const visitor = "mario typed his tax code RSSMRA80A01H501U here";

/** What the instrumentation may hand over: each kind of item, with free text where a visitor's text can land. */
const SAMPLES: readonly FaroItem[] = [
    {
        type: "exception",
        payload: {
            type: "TypeError",
            value: `Cannot read ${visitor}`,
            timestamp: "2026-12-10T10:00:00.000Z",
            context: { note: visitor },
            stacktrace: {
                frames: [
                    {
                        filename: "https://cocreiamo.com/assets/js/faro.js?v=1",
                        function: "send",
                        lineno: 3,
                        colno: 9,
                    },
                ],
            },
            trace: {
                trace_id: "4bf92f3577b34da6a3ce929d0e0e4736",
                span_id: "00f067aa0ba902b7",
            },
        },
        meta: {
            page: { url: "https://cocreiamo.com/it/?q=mario%20rossi#x" },
            browser: {
                name: "Firefox",
                userAgent: "Mozilla/5.0 (X11; Linux)",
                language: "it",
            },
            user: { email: "someone@example.com" },
            session: { id: "abc123", attributes: { note: visitor } },
        },
    },
    { type: "log", payload: { level: "log", message: visitor }, meta: {} },
    {
        type: "event",
        payload: {
            name: "faro.performance.navigation",
            attributes: {
                name: "https://cocreiamo.com/it/?utm=secret#frag",
                duration: "120",
                note: visitor,
            },
        },
        meta: {},
    },
    {
        type: "measurement",
        payload: { type: "web-vitals", values: { lcp: 1200, note: visitor } },
        meta: {},
    },
    {
        type: "trace",
        payload: {
            resourceSpans: [
                {
                    scopeSpans: [
                        {
                            spans: [
                                {
                                    name: "documentFetch",
                                    attributes: [
                                        {
                                            key: "http.url",
                                            value: {
                                                stringValue:
                                                    "https://cocreiamo.com/api?token=1",
                                            },
                                        },
                                        {
                                            key: "note",
                                            value: { stringValue: visitor },
                                        },
                                    ],
                                },
                            ],
                        },
                    ],
                },
            ],
        },
        meta: {},
    },
];

/** Every string that leaves the browser and could be what someone typed: words with spaces, a query, an address. */
function freeText(node: unknown, at = "item"): string[] {
    if (typeof node === "string")
        return /\s|[?#@]/.test(node) ? [`${at}: free text`] : [];
    if (Array.isArray(node))
        return node.flatMap((child, i) =>
            freeText(child, `${at}[${String(i)}]`),
        );
    if (node !== null && typeof node === "object")
        return Object.entries(node).flatMap(([name, child]) =>
            freeText(child, `${at}.${name}`),
        );
    return [];
}

const sent = (send: (item: FaroItem) => FaroItem | null) =>
    SAMPLES.flatMap((item) => {
        const out = send(item);
        return out === null ? [] : freeText(out, item.type);
    });

test("test_browser_telemetry_sends_only_allowed_metadata", () => {
    const { beforeSend } = build();
    assert.deepEqual(sent(beforeSend), []);
    const [exception, log] = SAMPLES.map((item) => beforeSend(item));
    assert.equal(log, null, "a console line is never sent");
    assert.deepEqual(exception?.meta, {
        page: { url: "/it/" },
        browser: { name: "Firefox" },
        session: { id: "abc123" },
    });
    assert.equal(
        (exception?.payload as { value?: string } | undefined)?.value,
        "TypeError",
    );
    assert.equal(allowed({ type: "unknown", payload: {}, meta: {} }), null);
});

test("test_browser_telemetry_sends_only_allowed_metadata_detects_violation", () => {
    // A filter that only cuts the query of URLs, as the telemetry did before the allowlist.
    const filterOnly = (item: FaroItem): FaroItem =>
        JSON.parse(JSON.stringify(item).replace(/\?[^"#]*/g, "")) as FaroItem;
    assert.deepEqual(
        sent(filterOnly),
        [
            "exception.payload.value",
            "exception.payload.context.note",
            "exception.meta.page.url",
            "exception.meta.browser.userAgent",
            "exception.meta.user.email",
            "exception.meta.session.attributes.note",
            "log.payload.message",
            "event.payload.attributes.name",
            "event.payload.attributes.note",
            "measurement.payload.values.note",
            "trace.payload.resourceSpans[0].scopeSpans[0].spans[0].attributes[1].value.stringValue",
        ].map((at) => `${at}: free text`),
    );
});
