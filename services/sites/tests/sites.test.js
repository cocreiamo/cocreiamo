import { env, SELF } from "cloudflare:test";
import { beforeEach, describe, expect, test } from "vitest";

import { parsePointer } from "../src/layout.js";
import { KEEP, prune, publish, rollback, versions } from "../src/publish.js";
import { cacheControl, contentType, resolve } from "../src/serve.js";
import { filesOf, storeOf } from "./store.js";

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
const site = (/** @type {string} */ home) => filesOf({ ...pages, "index.html": home });

/** @param {string} path @param {RequestInit} [init] @param {string} [host] */
const ask = (path, init, host = HOST) => SELF.fetch(`https://${host}${path}`, { redirect: "manual", ...init });
const live = async () => JSON.parse((await store().get("current.json")) ?? "{}").version;

// Every test starts from two empty buckets and the two sites in the list.
beforeEach(async () => {
    for (const [host, binding] of [
        [HOST, "SITE_COCREIAMO_WWW"],
        [OTHER, "SITE_IAMBILOTTA_WWW"],
    ])
        await env.SITES.put(host, JSON.stringify({ binding }));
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
        const again = await ask("/assets/site.css", { headers: { "If-None-Match": /** @type {string} */ (etag) } });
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
        expect(parsePointer(/** @type {string} */ (await store().get("current.json")))?.headers).toEqual({ "X-Site": "one" });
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
