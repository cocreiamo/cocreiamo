import assert from "node:assert/strict";
import { existsSync, readdirSync, readFileSync, statSync } from "node:fs";
import { join } from "node:path";
import test from "node:test";

import { receiverOrigin } from "../faro/config.ts";
import { headersFor, telemetryOn } from "../faro/flag.ts";

const site = "_site";
const on = await telemetryOn(process.env);
// The headers the build wrote for the state of the flag.
const headers = JSON.parse(readFileSync("_headers.json", "utf8")) as Record<
    string,
    string
>;

function pages(dir: string): string[] {
    return readdirSync(dir).flatMap((name) => {
        const path = join(dir, name);
        if (statSync(path).isDirectory()) return pages(path);
        return path.endsWith(".html") ? [path] : [];
    });
}

const csp = () => {
    const header = headers["Content-Security-Policy"];
    assert.ok(
        header,
        "_headers.json declares the Content-Security-Policy of the site",
    );
    return Object.fromEntries(
        header
            .split(";")
            .map((d) => d.trim().split(/\s+/))
            .filter((d) => d[0])
            .map(([name, ...sources]) => [name, sources] as const),
    ) as Record<string, string[]>;
};

test("every page but a reporting one loads the bundled Faro when the collector is on, none when off, and nothing from a CDN", () => {
    const found = pages(site);
    assert.ok(found.length > 0, "the site has pages");
    for (const page of found) {
        const html = readFileSync(page, "utf8");
        const loader = /<script[^>]+src="\/assets\/js\/faro\.js[^"]*"/i;
        const reporting = /<meta name="referrer" content="no-referrer"/.test(
            html,
        );
        if (on && !reporting)
            assert.match(html, loader, `${page} loads /assets/js/faro.js`);
        else assert.doesNotMatch(html, loader, `${page} loads no collector`);
        assert.doesNotMatch(
            html,
            /unpkg\.com|cdn\.jsdelivr|cdnjs/,
            `${page} loads nothing from a CDN`,
        );
    }
});

test("no page runs an inline script", () => {
    for (const page of pages(site)) {
        const html = readFileSync(page, "utf8");
        for (const tag of html.matchAll(/<script\b([^>]*)>/gi)) {
            const attrs = tag[1] ?? "";
            assert.ok(
                /\bsrc=/.test(attrs) ||
                    /type="application\/ld\+json"/.test(attrs),
                `${page}: inline script <script${attrs}>`,
            );
        }
    }
});

test("connect-src allows exactly the Faro receiver origin when the collector is on, nothing when off", () => {
    assert.deepEqual(
        [...(csp()["connect-src"] ?? [])],
        on ? [receiverOrigin] : ["'none'"],
    );
});

const policy = (h: Record<string, string>): string =>
    h["Content-Security-Policy"] ?? "";

test("the committed headers allow the receiver, and the flag off turns the policy to none", () => {
    const committed = JSON.parse(
        readFileSync("headers.json", "utf8"),
    ) as Record<string, string>;
    assert.match(
        policy(committed),
        new RegExp(`connect-src ${receiverOrigin};`),
    );
    assert.deepEqual(headersFor(committed, true), committed);
    assert.match(policy(headersFor(committed, false)), /connect-src 'none';/);
    assert.doesNotMatch(policy(headersFor(committed, false)), /faro/);
});

test("the flag is on unless TELEMETRY is off", async () => {
    assert.equal(await telemetryOn({}), true);
    assert.equal(await telemetryOn({ TELEMETRY: "on" }), true);
    assert.equal(await telemetryOn({ TELEMETRY: "" }), true);
    assert.equal(await telemetryOn({ TELEMETRY: "off" }), false);
    assert.equal(await telemetryOn({ TELEMETRY: " OFF " }), false);
});

test("the CSP allows no inline code, no eval, no wildcard and no foreign script", () => {
    const directives = csp();
    assert.deepEqual(directives["script-src"], ["'self'"]);
    assert.deepEqual(directives["default-src"], ["'self'"]);
    assert.deepEqual(directives["object-src"], ["'none'"]);
    assert.deepEqual(directives["frame-ancestors"], ["'none'"]);
    for (const [name, sources] of Object.entries(directives)) {
        for (const source of sources) {
            assert.doesNotMatch(
                source,
                /unsafe-|^\*$|^https?:$/,
                `${name} allows ${source}`,
            );
        }
    }
});

test("the bundle talks to the receiver only, and is absent when the flag is off", () => {
    if (!on) {
        assert.equal(existsSync("_site/assets/js/faro.js"), false);
        return;
    }
    const bundle = readFileSync("_site/assets/js/faro.js", "utf8");
    assert.ok(bundle.includes(receiverOrigin), "the receiver is in the bundle");
    assert.doesNotMatch(bundle, /sourceMappingURL/);
});
