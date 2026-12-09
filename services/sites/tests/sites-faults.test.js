import { env } from "cloudflare:test";
import { afterEach, beforeEach, describe, expect, test, vi } from "vitest";

import site from "../src/index.js";
import { publish, rollback } from "../src/publish.js";
import { contentType, resolve } from "../src/serve.js";
import { filesOf, storeOf } from "./store.js";

// The binding SITE_IAMBILOTTA_WWW is a real resource that the pipeline renames: work/2026-12-09-rename-the-bucket-of-the-personal-site-to-its-codename.md
const HOST = "cocreiamo.com";
// The pointer a Worker has read is kept per bucket for the life of the module. The tests that move
// the clock into the future use a bucket of their own, so that no other test finds a pointer that
// looks younger than the time it asks at.
const CLOCK_HOST = "mellow-river.example";
const store = () => storeOf(env.SITE_COCREIAMO_WWW);
const clocked = () => storeOf(env.SITE_IAMBILOTTA_WWW);
const pages = (/** @type {string} */ home) => filesOf({ "index.html": home, "404.html": "lost" });

/** @param {string} path @param {Record<string, unknown>} settings @param {string} [host] */
const ask = (path, settings, host = HOST) =>
    site.fetch(new Request(`https://${host}${path}`), /** @type {any} */ ({ ...env, ...settings }));

beforeEach(async () => {
    await env.SITES.put(HOST, JSON.stringify({ binding: "SITE_COCREIAMO_WWW" }));
    await env.SITES.put(CLOCK_HOST, JSON.stringify({ binding: "SITE_IAMBILOTTA_WWW" }));
    for (const bucket of [store(), clocked()]) await bucket.remove(await bucket.list(""));
});
afterEach(() => vi.restoreAllMocks());

describe("the pointer a Worker trusts", () => {
    test("test_a_rollback_is_seen_once_the_pointer_has_expired_and_not_before", async () => {
        // Far from any earlier test, so that no pointer cached by one of them is still young.
        const start = Date.now() + 7 * 86_400_000;
        const clock = vi.spyOn(Date, "now").mockReturnValue(start);
        const settings = { POINTER_TTL_MS: 10_000 };
        await publish(clocked(), { version: "v1", files: pages("one") });
        await publish(clocked(), { version: "v2", files: pages("two") });
        expect(await (await ask("/", settings, CLOCK_HOST)).text()).toBe("two");

        await rollback(clocked());
        clock.mockReturnValue(start + 9_999);
        expect(await (await ask("/", settings, CLOCK_HOST)).text(), "within the time it trusts what it read").toBe("two");
        clock.mockReturnValue(start + 10_000);
        expect(await (await ask("/", settings, CLOCK_HOST)).text(), "at the time it reads again").toBe("one");
    });

    test("test_a_rollback_is_seen_at_once_when_the_time_is_zero", async () => {
        vi.spyOn(Date, "now").mockReturnValue(Date.now() + 14 * 86_400_000);
        await publish(clocked(), { version: "v1", files: pages("one") });
        await publish(clocked(), { version: "v2", files: pages("two") });
        expect(await (await ask("/", { POINTER_TTL_MS: 0 }, CLOCK_HOST)).text()).toBe("two");
        await rollback(clocked());
        expect(await (await ask("/", { POINTER_TTL_MS: 0 }, CLOCK_HOST)).text()).toBe("one");
    });
});

describe("the list of sites", () => {
    test("test_a_name_that_is_not_in_the_list_answers_not_found", async () => {
        expect((await ask("/", {}, "unknown.example")).status).toBe(404);
    });

    test("test_a_bound_name_with_no_bucket_binding_answers_not_found", async () => {
        await env.SITES.put("orphan.example", JSON.stringify({ binding: "NO_SUCH_BUCKET" }));
        const response = await ask("/", {}, "orphan.example");
        expect(response.status).toBe(404);
        expect(await response.text()).toContain("No site answers");
    });

    test("test_an_entry_that_names_no_binding_answers_not_found", async () => {
        await env.SITES.put("empty.example", JSON.stringify({}));
        expect((await ask("/", {}, "empty.example")).status).toBe(404);
    });

    test("test_a_site_that_was_never_published_answers_unavailable", async () => {
        expect((await ask("/", { POINTER_TTL_MS: 0 })).status).toBe(503);
    });
});

describe("the path a request asks for", () => {
    test.each([
        ["/%E0", null],
        ["/a%00b", null],
        ["/a\\b", null],
        ["/a%5Cb", null],
        ["/a/../b", null],
        ["/a/./b", null],
        ["/.env", null],
        ["/a/.git/config", null],
        ["/_hidden/x.css", null],
        ["/a/_hidden/x.css", null],
        ["/_pagefind/pagefind.js", { file: "_pagefind/pagefind.js" }],
        ["/.well-known/security.txt", { file: ".well-known/security.txt" }],
        ["/a/.well-known/security.txt", null],
        ["/", { file: "index.html" }],
        ["/about/", { file: "about/index.html" }],
        ["/about", { redirect: "/about/" }],
        ["/file.css", { file: "file.css" }],
    ])("test_request_path_resolved_or_refused", (path, expected) => {
        expect(resolve(path)).toEqual(expected);
    });

    test("test_an_svg_is_not_given_a_charset", () => {
        expect(contentType("a.svg")).toBe("image/svg+xml");
        expect(contentType("a.json")).toBe("application/json; charset=utf-8");
    });
});
