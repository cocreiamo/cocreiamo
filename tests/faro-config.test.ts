import assert from "node:assert/strict";
import test from "node:test";

import {
    buildConfig,
    CAPTURE_CONSOLE,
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
