import { describe, expect, test } from "vitest";

import { check, pageFaults, policyFaults } from "../src/check.js";
import { filesOf } from "./store.js";

const policy = { "Content-Security-Policy": "default-src 'self'; script-src 'self'" };
const page = (/** @type {string} */ body) => `<!doctype html><html><head></head><body>${body}</body></html>`;

describe("the standards of a site", () => {
    test("test_site_declares_content_security_policy", async () => {
        expect(policyFaults(policy)).toEqual([]);
        expect(policyFaults({ "content-security-policy": "default-src 'self'" })).toEqual([]);
        expect(policyFaults({})).toHaveLength(1);
        expect(policyFaults(undefined)).toHaveLength(1);
        expect(policyFaults({ "Content-Security-Policy": "  " })).toHaveLength(1);
        expect(policyFaults({ "Content-Security-Policy": "script-src 'self'" })).toHaveLength(1);
        expect(policyFaults({ "Content-Security-Policy": "default-src 'self'\r\nX-Other: 1" })).toHaveLength(1);
        const site = filesOf({ "index.html": page("<p>home</p>") });
        expect(await check({ files: site, headers: policy })).toEqual([]);
        expect(await check({ files: site, headers: {} })).toHaveLength(1);
    });

    test("test_nothing_loaded_from_third_party_host", async () => {
        const own = page(
            '<script src="/assets/js/site.js"></script><img src="assets/a.png" srcset="/a.png 1x, /b.png 2x">' +
                '<link rel="stylesheet" href="/assets/css/site.css"><a href="https://example.org/">elsewhere</a>' +
                '<link rel="canonical" href="https://example.org/"><link rel="alternate" href="https://example.org/feed.xml">',
        );
        expect(pageFaults("index.html", own)).toEqual([]);

        const foreign = [
            '<script src="https://cdn.example/x.js"></script>',
            '<script src="//cdn.example/x.js"></script>',
            '<img src="https://img.example/a.png">',
            '<img src="/a.png" srcset="/a.png 1x, https://img.example/b.png 2x">',
            '<link rel="stylesheet" href="https://fonts.example/css">',
            '<link rel="preconnect" href="https://fonts.example">',
            '<iframe src="https://video.example/embed"></iframe>',
            '<video poster="https://img.example/p.jpg"></video>',
            '<SCRIPT SRC="HTTPS://CDN.EXAMPLE/X.JS"></SCRIPT>',
        ];
        for (const tag of foreign) expect(pageFaults("index.html", page(tag)), tag).toHaveLength(1);

        const site = filesOf({
            "index.html": page("<p>home</p>"),
            "about/index.html": page(foreign[0]),
            "assets/x.js": "https://cdn.example/x.js",
        });
        const faults = await check({ files: site, headers: policy });
        expect(faults).toHaveLength(1);
        expect(faults[0]).toContain("about/index.html");
        expect(await check({ files: filesOf({ "a.html": page("") }), headers: policy })).toEqual(["the site has no index.html"]);
    });
});
