import assert from "node:assert/strict";
import test from "node:test";

import {
    buildConfig,
    parseEnvironment,
    RECEIVER,
    receiverOrigin,
    sanitizeUrl,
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

test("every event is kept: no sampling", () => {
    const faro = build();
    assert.equal(faro.sessionTracking.samplingRate, 1);
});

test("no user is set and no storage outlives the tab", () => {
    const faro = build();
    assert.equal("user" in faro, false);
    assert.equal(faro.sessionTracking.persistent, false);
});

test("sanitizeUrl drops the query string and the fragment", () => {
    assert.equal(
        sanitizeUrl("https://example.com/a/b?email=x%40y.z&token=1#frag"),
        "https://example.com/a/b",
    );
    assert.equal(sanitizeUrl("https://example.com/"), "https://example.com/");
    assert.equal(sanitizeUrl("not a url"), "not a url");
});

test("beforeSend strips the query of the page URL and of the event attributes", () => {
    const { beforeSend } = build();
    const item = beforeSend({
        meta: { page: { url: "https://example.com/p?mail=a@b.c" } },
        payload: {
            attributes: {
                url: "https://example.com/q?x=1#y",
                other: "kept?yes",
            },
        },
    });
    assert.equal(item.meta?.page?.url, "https://example.com/p");
    assert.equal(item.payload.attributes.url, "https://example.com/q");
    assert.equal(item.payload.attributes.other, "kept?yes");
});

test("beforeSend lets an item without a page through", () => {
    const { beforeSend } = build();
    assert.deepEqual(beforeSend({ meta: {}, payload: {} }), {
        meta: {},
        payload: {},
    });
});

const span = (key: string, stringValue: string) => ({
    key,
    value: { stringValue },
});

test("beforeSend strips URLs inside trace spans (OTLP attributes)", () => {
    const { beforeSend } = build();
    const item = beforeSend({
        meta: {},
        payload: {
            resourceSpans: [
                {
                    scopeSpans: [
                        {
                            spans: [
                                {
                                    attributes: [
                                        span(
                                            "http.url",
                                            "https://example.com/api?token=1",
                                        ),
                                        span(
                                            "location.href",
                                            "https://example.com/p?mail=a@b.c#x",
                                        ),
                                        span("component", "fetch?x"),
                                    ],
                                },
                            ],
                        },
                    ],
                },
            ],
        },
    });
    const attrs =
        item.payload.resourceSpans[0].scopeSpans[0].spans[0].attributes;
    assert.equal(attrs[0].value.stringValue, "https://example.com/api");
    assert.equal(attrs[1].value.stringValue, "https://example.com/p");
    assert.equal(attrs[2].value.stringValue, "fetch?x");
});

test("beforeSend strips a URL whatever the attribute is called (performance events use name)", () => {
    const { beforeSend } = build();
    const item = beforeSend({
        meta: {},
        payload: {
            name: "faro.performance.navigation",
            attributes: {
                name: "https://example.com/it/?utm=secret#frag",
                referrer: "https://other.example.org/p?q=1",
                note: "see https://x.y/z?a=1 for more",
            },
        },
    });
    assert.equal(item.payload.attributes.name, "https://example.com/it/");
    assert.equal(
        item.payload.attributes.referrer,
        "https://other.example.org/p",
    );
    assert.equal(
        item.payload.attributes.note,
        "see https://x.y/z?a=1 for more",
    );
});

test("beforeSend strips a URL value inside OTLP attributes whatever the key", () => {
    const { beforeSend } = build();
    const item = beforeSend({
        meta: {},
        payload: {
            attrs: [
                {
                    key: "anything",
                    value: { stringValue: "https://example.com/a?b=c" },
                },
            ],
        },
    });
    assert.equal(
        item.payload.attrs[0].value.stringValue,
        "https://example.com/a",
    );
});
