import assert from "node:assert/strict";
import { readdirSync, readFileSync, statSync } from "node:fs";
import { join } from "node:path";
import test from "node:test";

import { receiverOrigin } from "../faro/config.js";

const site = "_site";
const headers = JSON.parse(readFileSync("headers.json", "utf8"));

function pages(dir) {
    return readdirSync(dir).flatMap((name) => {
        const path = join(dir, name);
        if (statSync(path).isDirectory()) return pages(path);
        return path.endsWith(".html") ? [path] : [];
    });
}

const csp = () => {
    const header = [null, headers["Content-Security-Policy"]];
    assert.ok(
        header[1],
        "headers.json declares the Content-Security-Policy of the site",
    );
    return Object.fromEntries(
        header[1]
            .split(";")
            .map((d) => d.trim().split(/\s+/))
            .filter((d) => d[0])
            .map(([name, ...sources]) => [name, sources]),
    );
};

test("every page loads the bundled Faro and nothing from a CDN", () => {
    const found = pages(site);
    assert.ok(found.length > 0, "the site has pages");
    for (const page of found) {
        const html = readFileSync(page, "utf8");
        assert.match(
            html,
            /<script[^>]+src="\/assets\/js\/faro\.js[^"]*"/,
            `${page} loads /assets/js/faro.js`,
        );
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
        for (const tag of html.matchAll(/<script\b([^>]*)>/g)) {
            const attrs = tag[1];
            assert.ok(
                /\bsrc=/.test(attrs) ||
                    /type="application\/ld\+json"/.test(attrs),
                `${page}: inline script <script${attrs}>`,
            );
        }
    }
});

test("connect-src allows exactly the Faro receiver origin", () => {
    assert.deepEqual([...csp()["connect-src"]], [receiverOrigin]);
});

test("the CSP allows no inline code, no eval, no wildcard and no foreign script", () => {
    const policy = csp();
    assert.deepEqual(policy["script-src"], ["'self'"]);
    assert.deepEqual(policy["default-src"], ["'self'"]);
    assert.deepEqual(policy["object-src"], ["'none'"]);
    assert.deepEqual(policy["frame-ancestors"], ["'none'"]);
    for (const [name, sources] of Object.entries(policy)) {
        for (const source of sources) {
            assert.doesNotMatch(
                source,
                /unsafe-|^\*$|^https?:$/,
                `${name} allows ${source}`,
            );
        }
    }
});

test("the bundle talks to the receiver only", () => {
    const bundle = readFileSync("_site/assets/js/faro.js", "utf8");
    assert.ok(bundle.includes(receiverOrigin), "the receiver is in the bundle");
    assert.doesNotMatch(bundle, /sourceMappingURL/);
});
