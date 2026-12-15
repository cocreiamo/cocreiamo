import assert from "node:assert/strict";
import { readdirSync, readFileSync, statSync } from "node:fs";
import { join } from "node:path";
import test from "node:test";

const site = "_site";
const telemetry = "https://faro.cocreiamo.com";
const headers = readFileSync("_site/_headers", "utf8");

function pages(dir: string): string[] {
    return readdirSync(dir).flatMap((name) => {
        const path = join(dir, name);
        if (statSync(path).isDirectory()) return pages(path);
        return path.endsWith(".html") ? [path] : [];
    });
}

const csp = () => {
    const header = /Content-Security-Policy: (.*)/.exec(headers)?.[1];
    assert.ok(header, "_headers declares the Content-Security-Policy");
    return Object.fromEntries(
        header
            .split(";")
            .map((d) => d.trim().split(/\s+/))
            .filter((d) => d[0])
            .map(([name, ...sources]) => [name, sources] as const),
    ) as Record<string, string[]>;
};

test("every page but a reporting one loads the telemetry of this domain, and nothing from a CDN", () => {
    const found = pages(site);
    assert.ok(found.length > 0, "the site has pages");
    for (const page of found) {
        const html = readFileSync(page, "utf8");
        const loader = `<script src="${telemetry}/faro.js" defer>`;
        const reporting = /<meta name="referrer" content="no-referrer"/.test(
            html,
        );
        assert.equal(html.includes(loader), !reporting, page);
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

test("the pages may send to the telemetry of this domain only", () => {
    assert.deepEqual(
        [...(csp()["connect-src"] ?? [])],
        [telemetry],
    );
});

test("the CSP allows no inline code, no eval, no wildcard and no other script", () => {
    const directives = csp();
    assert.deepEqual(directives["script-src"], ["'self'", telemetry]);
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
