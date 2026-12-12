import { env, SELF } from "cloudflare:test";
import { beforeEach, describe, expect, test } from "vitest";

import { cleanLinks, fonts, links, MAX_LINK, target } from "../src/hints.ts";
import { parsePointer } from "../src/layout.ts";
import { KEEP, prune, publish, rollback, versions } from "../src/publish.ts";
import { cacheControl, contentType, resolve, serve } from "../src/serve.ts";
import type { SiteFile } from "../src/types.ts";
import { filesOf, storeOf } from "./store.ts";

// The binding SITE_IAMBILOTTA_WWW is a real resource that the pipeline renames: work/2026-12-09-rename-the-bucket-of-the-personal-site-to-its-codename.md
const HOST = "cocreiamo.com";
const OTHER = "mellow-river.example";
const store = () => storeOf(env.SITE_COCREIAMO_WWW);
const other = () => storeOf(env.SITE_IAMBILOTTA_WWW);

const pages = {
    "index.html": "home",
    "about/index.html": "about",
    "404.html": "lost",
    "assets/site.css": "css",
    "assets/app-0123abcd.js": "js",
    ".well-known/security.txt": "contact",
};
const site = (home: string) => filesOf({ ...pages, "index.html": home });

const ask = (path: string, init?: RequestInit, host = HOST) => SELF.fetch(`https://${host}${path}`, { redirect: "manual", ...init });
const live = async () => (JSON.parse((await store().get("current.json")) ?? "{}") as { version?: string }).version;

// Every test starts from two empty buckets and the two sites in the list.
beforeEach(async () => {
    const sites: [string, string][] = [
        [HOST, "SITE_COCREIAMO_WWW"],
        [OTHER, "SITE_IAMBILOTTA_WWW"],
    ];
    for (const [host, binding] of sites) await env.SITES.put(host, JSON.stringify({ binding }));
    for (const bucket of [store(), other()]) await bucket.remove(await bucket.list(""));
});

describe("serving", () => {
    test("test_folder_served_by_its_index_page", async () => {
        await publish(store(), { version: "v1", files: site("home") });
        expect(await (await ask("/")).text()).toBe("home");
        expect(await (await ask("/about/")).text()).toBe("about");
    });

    test("test_folder_without_slash_redirected", async () => {
        await publish(store(), { version: "v1", files: site("home") });
        const response = await ask("/about?x=1");
        expect(response.status).toBe(308);
        expect(response.headers.get("Location")).toBe("/about/?x=1");
    });

    test("test_missing_path_answers_not_found", async () => {
        await publish(store(), { version: "v1", files: site("home") });
        for (const path of ["/nope/", "/nope", "/nope.css"]) {
            const response = await ask(path);
            expect(response.status, path).toBe(404);
            expect(await response.text(), path).toBe("lost");
        }
    });

    test("test_missing_path_answers_not_found_without_a_page", async () => {
        await publish(store(), { version: "v1", files: filesOf({ "index.html": "home" }) });
        expect((await ask("/nope/")).status).toBe(404);
    });

    test("test_only_live_version_reachable", async () => {
        await publish(store(), { version: "v1", files: site("old") });
        await publish(store(), { version: "v2", files: site("new") });
        expect(await (await ask("/")).text()).toBe("new");
        for (const path of ["/../v1/index.html", "/%2e%2e/v1/index.html", "/..%2fv1/index.html"]) {
            const response = await ask(path);
            expect(await response.text(), path).not.toBe("old");
        }
    });

    test("test_build_files_not_public", async () => {
        await publish(store(), { version: "v1", files: site("home") });
        expect((await ask("/_site.json")).status).toBe(404);
        expect(await (await ask("/.well-known/security.txt")).text()).toBe("contact");
        expect(resolve("/.git/config")).toBeNull();
        expect(resolve("/a/.env")).toBeNull();
    });

    test("test_every_file_has_type_and_cache_rule", async () => {
        expect(contentType("a/b.css")).toBe("text/css; charset=utf-8");
        expect(contentType("index.html")).toBe("text/html; charset=utf-8");
        expect(contentType("a/b.woff2")).toBe("font/woff2");
        expect(contentType("a/b.unknown-kind")).toBe("application/octet-stream");
        expect(cacheControl("index.html")).toBe("no-cache");
        expect(cacheControl("assets/app-0123abcd.js")).toBe("public, max-age=31536000, immutable");
        expect(cacheControl("assets/site.css")).toBe("public, max-age=300");
        await publish(store(), { version: "v1", files: site("home") });
        expect((await ask("/assets/site.css")).headers.get("Content-Type")).toBe("text/css; charset=utf-8");
    });

    test("test_every_response_carries_security_headers", async () => {
        await publish(store(), { version: "v1", files: site("home"), headers: { "Content-Security-Policy": "default-src 'self'" } });
        for (const path of ["/", "/nope/", "/about"]) {
            const response = await ask(path);
            expect(response.headers.get("X-Content-Type-Options"), path).toBe("nosniff");
            expect(response.headers.get("Strict-Transport-Security"), path).toBeTruthy();
        }
        expect((await ask("/")).headers.get("Content-Security-Policy")).toBe("default-src 'self'");
    });

    test("test_site_headers_added", async () => {
        await publish(store(), { version: "v1", files: site("home"), headers: { "X-Site": "one" } });
        for (const path of ["/", "/nope/"]) expect((await ask(path)).headers.get("X-Site"), path).toBe("one");
    });

    test("test_unchanged_file_not_sent_again", async () => {
        await publish(store(), { version: "v1", files: site("home") });
        const first = await ask("/assets/site.css");
        const etag = first.headers.get("ETag");
        expect(etag).toBeTruthy();
        const again = await ask("/assets/site.css", { headers: { "If-None-Match": etag as string } });
        expect(again.status).toBe(304);
        expect(await again.text()).toBe("");
    });

    test("test_only_reading_methods_answered", async () => {
        await publish(store(), { version: "v1", files: site("home") });
        const head = await ask("/", { method: "HEAD" });
        expect(head.status).toBe(200);
        expect(await head.text()).toBe("");
        const post = await ask("/", { method: "POST" });
        expect(post.status).toBe(405);
        expect(post.headers.get("Allow")).toBe("GET, HEAD");
    });

    test("test_each_name_served_from_its_own_bucket", async () => {
        await publish(store(), { version: "v1", files: site("first site") });
        await publish(other(), { version: "v1", files: site("second site") });
        expect(await (await ask("/")).text()).toBe("first site");
        expect(await (await ask("/", {}, OTHER)).text()).toBe("second site");
        expect((await ask("/", {}, "unknown.example")).status).toBe(404);
    });

    test("test_unpublished_site_says_so", async () => {
        expect((await ask("/")).status).toBe(503);
    });
});

describe("publishing", () => {
    test("test_pointer_moved_last", async () => {
        await publish(store(), { version: "2026-01-01T00-00-00Z", files: site("one"), headers: { "X-Site": "one" } });
        expect(await live()).toBe("2026-01-01T00-00-00Z");
        expect(await store().get("versions/2026-01-01T00-00-00Z/index.html")).toBe("one");
        expect(parsePointer((await store().get("current.json")) as string)?.headers).toEqual({ "X-Site": "one" });
    });

    test("test_failed_publication_changes_nothing", async () => {
        await publish(store(), { version: "v1", files: site("one") });
        const broken = [
            ...site("two"),
            {
                path: "late.html",
                read: async () => {
                    throw new Error("the upload stopped");
                },
            },
        ];
        await expect(publish(store(), { version: "v2", files: broken })).rejects.toThrow(/the upload stopped/);
        expect(await live()).toBe("v1");
        expect(await (await ask("/")).text()).toBe("one");
    });

    test("test_invalid_site_refused", async () => {
        await expect(publish(store(), { version: "../x", files: site("one") })).rejects.toThrow(/not a version name/);
        await expect(publish(store(), { version: "v1", files: filesOf({ "a.html": "" }) })).rejects.toThrow(/no index.html/);
        await expect(publish(store(), { version: "v1", files: site("one"), headers: { "X-A": "a\r\nX-B: b" } })).rejects.toThrow(
            /one line/,
        );
        await expect(publish(store(), { version: "v1", files: site("one"), headers: { "X A": "a" } })).rejects.toThrow(/not a header name/);
        expect(await store().list("")).toEqual([]);
        await publish(store(), { version: "v1", files: site("one") });
        await expect(publish(store(), { version: "v1", files: site("again") })).rejects.toThrow(/already in the bucket/);
    });

    test("test_newest_versions_kept", async () => {
        for (let n = 1; n <= KEEP + 2; n++) await publish(store(), { version: `v${n}`, files: site(`${n}`) });
        expect(await versions(store())).toEqual(["v3", "v4", "v5", "v6", "v7"]);
        expect(await store().get("versions/v1/index.html")).toBeNull();
    });

    test("test_live_version_never_removed", async () => {
        for (let n = 1; n <= KEEP; n++) await publish(store(), { version: `v${n}`, files: site(`${n}`) });
        await rollback(store(), "v1");
        await store().put("versions/v6/index.html", "six", "text/html");
        await store().put("versions/v7/index.html", "seven", "text/html");
        await prune(store());
        expect(await versions(store())).toContain("v1");
        expect(await (await ask("/")).text()).toBe("1");
    });

    test("test_rollback_points_at_earlier_version", async () => {
        for (const version of ["v1", "v2", "v3"]) await publish(store(), { version, files: site(version), headers: { "X-Site": version } });
        expect(await rollback(store())).toEqual({ from: "v3", to: "v2" });
        const back = await ask("/");
        expect(await back.text()).toBe("v2");
        expect(back.headers.get("X-Site")).toBe("v2");
        expect(await rollback(store(), "v3")).toEqual({ from: "v2", to: "v3" });
        await expect(rollback(store(), "v9")).rejects.toThrow(/not in the bucket/);
        await rollback(store(), "v1");
        await expect(rollback(store())).rejects.toThrow(/no earlier version/);
    });

    test("test_damaged_pointer_is_unpublished_site", async () => {
        expect(parsePointer("not json")).toBeNull();
        expect(parsePointer('{"version":"../other"}')).toBeNull();
        expect(parsePointer('{"version":"v1","headers":{"X":"a\\nb"}}')).toBeNull();
        await store().put("current.json", '{"version":"../other"}', "application/json");
        expect((await ask("/")).status).toBe(503);
    });
});

// A page that names its stylesheet and a stylesheet that declares a font, as a build emits them.
const styled = filesOf({
    ...pages,
    "index.html": '<html><head><link rel="stylesheet" href="/assets/site-0123abcd.css"></head><body>home</body></html>',
    "about/index.html": '<link rel="stylesheet" href="../assets/site-0123abcd.css"><p>about</p>',
    "assets/site-0123abcd.css": '@font-face{font-family:A;src:url("../fonts/a-89abcdef.woff2") format("woff2")}body{font-family:A}',
    "fonts/a-89abcdef.woff2": "font",
});

// What a built page names as critical and its response does not announce, read without the code under test.
async function unannounced(files: SiteFile[], response: (path: string) => Promise<Response>): Promise<string[]> {
    const missing: string[] = [];
    for (const file of files.filter((each) => each.path.endsWith(".html"))) {
        const html = String(await file.read());
        const sheets = [...html.matchAll(/<link rel="stylesheet" href="([^"]+)"/g)].map(([, href]) => href ?? "");
        if (!sheets.length) continue;
        const url = `/${file.path.replace(/index\.html$/, "")}`;
        const link = (await response(url)).headers.get("Link") ?? "";
        for (const sheet of sheets) {
            const path = new URL(sheet, `https://site${url}`).pathname;
            if (!link.includes(`<${path}>; rel=preload; as=style`)) missing.push(`${url}: ${path}`);
        }
        if (!link.includes("</fonts/a-89abcdef.woff2>; rel=preload; as=font")) missing.push(`${url}: /fonts/a-89abcdef.woff2`);
    }
    return missing;
}

describe("early hints", () => {
    test("test_every_page_announces_its_critical_assets", async () => {
        await publish(store(), { version: "v1", files: styled });
        expect(await unannounced(styled, (path) => ask(path))).toEqual([]);
        expect((await ask("/assets/site-0123abcd.css")).headers.get("Link")).toBeNull();
        // What is not announced: another host, data, a path out of the site, a font that is not woff2 or not in the site.
        expect(target("a/b.html", "https://cdn.example/x.css")).toBeNull();
        expect(target("a/b.html", "//cdn.example/x.css")).toBeNull();
        expect(target("a/b.html", "data:text/css,x")).toBeNull();
        expect(target("a/b.html", "../../x.css")).toBeNull();
        expect(target("a/b.html", "?v=1")).toBeNull();
        expect(target("a/b.html", "./c/../d.css?v=1#x")).toBe("a/d.css");
        expect(fonts("s.css", "@font-face{src:url(a.woff) format('woff'), url('b.woff2')} p{background:url(c.woff2)}")).toEqual([
            "b.woff2",
        ]);
        const many = Object.fromEntries(Array.from({ length: 80 }, (_, at) => [`assets/s${at}-0123abcd.css`, "p{}"]));
        const page = Object.keys(many)
            .map((path) => `<link rel="stylesheet" href="/${path}">`)
            .join("");
        const bytes = new TextEncoder().encode(page + '<link rel="stylesheet" href="/missing.css">');
        const long = await links([...filesOf(many), { path: "index.html", read: async () => bytes }]);
        expect(long["index.html"]?.length).toBeLessThanOrEqual(MAX_LINK);
        expect(long["index.html"]).not.toContain("missing.css");
        expect(cleanLinks(null)).toEqual({});
        expect(() => cleanLinks([])).toThrow();
        expect(() => cleanLinks({ "index.html": "a\nb" })).toThrow();
        expect(parsePointer('{"version":"v1","links":{"index.html":"a\\nb"}}')).toBeNull();
    });

    test("test_every_page_announces_its_critical_assets_detects_violation", async () => {
        await publish(store(), { version: "v1", files: styled });
        const folder = `versions/v1`;
        const silent = (path: string) => serve(new Request(`https://${HOST}${path}`), { bucket: env.SITE_COCREIAMO_WWW, folder });
        expect(await unannounced(styled, silent)).toEqual([
            "/: /assets/site-0123abcd.css",
            "/: /fonts/a-89abcdef.woff2",
            "/about/: /assets/site-0123abcd.css",
            "/about/: /fonts/a-89abcdef.woff2",
        ]);
    });
});
