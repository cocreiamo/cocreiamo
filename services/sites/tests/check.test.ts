import { describe, expect, test } from "vitest";

import { check, hostFaults, pageFaults, policyFaults, policyHosts } from "../src/check.ts";
import { filesOf } from "./store.ts";

const policy = { "Content-Security-Policy": "default-src 'self'; script-src 'self'" };
const page = (body: string) => `<!doctype html><html><head></head><body>${body}</body></html>`;

const code = (text: string) => [{ path: "assets/js/app.js", text }];
const connect = (sources: string) => ({ "Content-Security-Policy": `default-src 'self'; connect-src ${sources}` });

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
            "about/index.html": page(foreign[0] ?? ""),
            "assets/x.js": "fetch('/x')",
        });
        const faults = await check({ files: site, headers: policy });
        expect(faults).toHaveLength(1);
        expect(faults[0]).toContain("about/index.html");
        expect(await check({ files: filesOf({ "a.html": page("") }), headers: policy })).toEqual(["the site has no index.html"]);
    });

    const reasoned = { hosts: [{ host: "collector.example", reason: "receives the errors of the pages" }] };

    test("test_every_host_a_site_names_is_declared", async () => {
        expect(hostFaults({ files: code("fetch('/a')"), headers: connect("'self' data:") })).toEqual([]);
        expect(
            hostFaults({
                files: code("fetch('https://collector.example/x')"),
                headers: connect("https://collector.example"),
                hosts: reasoned,
            }),
        ).toEqual([]);
        expect(hostFaults({ files: [], headers: connect("collector.example:443"), hosts: reasoned })).toEqual([]);
        const style = [{ path: "a.css", text: "/*! https://tailwindcss.com */ body{margin:0}" }];
        expect(hostFaults({ files: style, headers: connect("'self'") })).toEqual([]);
        const site = filesOf({ "index.html": page("<p>home</p>"), "assets/js/app.js": "fetch('https://collector.example/x')" });
        expect(await check({ files: site, headers: connect("https://collector.example"), hosts: reasoned })).toEqual([]);
    });

    test("test_every_host_a_site_names_is_declared_detects_violation", async () => {
        const undeclaredPolicy = hostFaults({ files: [], headers: connect("https://faro.example") });
        expect(undeclaredPolicy).toHaveLength(1);
        expect(undeclaredPolicy[0]).toContain("faro.example");
        expect(
            hostFaults({ files: code("new WebSocket('wss://live.example/s')"), headers: connect("'self'"), hosts: reasoned }),
        ).toHaveLength(1);
        expect(hostFaults({ files: [], headers: connect("*"), hosts: reasoned })).toHaveLength(1);
        expect(
            hostFaults({
                files: [],
                headers: connect("https://collector.example"),
                hosts: { hosts: [{ host: "collector.example", reason: "" }] },
            }),
        ).toHaveLength(2);
        expect(hostFaults({ files: [], headers: {}, hosts: { hosts: "collector.example" } })).toHaveLength(1);
        expect(
            hostFaults({ files: [], headers: {}, hosts: { hosts: [{ host: "*.example", reason: "any host of the zone" }] } }),
        ).toHaveLength(1);
        expect(policyHosts("not headers")).toEqual([]);
        expect(
            hostFaults({
                files: [{ path: "a.css", text: "@font-face{src:url(https://fonts.example/f.woff2)}" }],
                headers: connect("'self'"),
            }),
        ).toHaveLength(1);
        const site = filesOf({ "index.html": page("<p>home</p>"), "assets/js/app.js": "fetch('https://faro.example/x')" });
        const faults = await check({ files: site, headers: policy });
        expect(faults).toHaveLength(1);
        expect(faults[0]).toContain("assets/js/app.js");
    });
});
