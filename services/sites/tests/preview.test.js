import { env, SELF } from "cloudflare:test";
import { beforeEach, describe, expect, test } from "vitest";

import { previewName, publishedAt } from "../src/layout.js";
import { prefixed, publish } from "../src/publish.js";
import { filesOf, storeOf } from "./store.js";

const LIVE = "cocreiamo.com";
const PREVIEW = "preview.cocreiamo.com";
const live = () => storeOf(env.SITE_COCREIAMO_WWW);
const previews = () => storeOf(/** @type {R2Bucket} */ (/** @type {any} */ (env).SITE_COCREIAMO_WWW_PREVIEW));
const pull = (/** @type {number} */ number) => prefixed(previews(), `pr-${number}/`);
const DAY = 86_400_000;
const stamp = (/** @type {number} */ ago = 0) =>
    new Date(Date.now() - ago)
        .toISOString()
        .replace(/\.\d+Z$/, "Z")
        .replaceAll(":", "-");
const pages = (/** @type {string} */ home) => filesOf({ "index.html": home, "about/index.html": "about", "404.html": "lost" });

/** @param {string} path @param {string} host */
const ask = (path, host) => SELF.fetch(`https://${host}${path}`, { redirect: "manual" });

beforeEach(async () => {
    await env.SITES.put(LIVE, JSON.stringify({ binding: "SITE_COCREIAMO_WWW" }));
    await env.SITES.put(PREVIEW, JSON.stringify({ binding: "SITE_COCREIAMO_WWW_PREVIEW", preview: true }));
    for (const bucket of [live(), previews()]) await bucket.remove(await bucket.list(""));
});

describe("a preview of a pull request", () => {
    test("test_a_preview_is_served_at_the_name_of_its_pull_request", async () => {
        await publish(live(), { version: stamp(), files: pages("live") });
        await publish(pull(12), { version: stamp(), files: pages("twelve") });
        await publish(pull(13), { version: stamp(), files: pages("thirteen") });
        expect(await (await ask("/", `pr-12.${PREVIEW}`)).text()).toBe("twelve");
        expect(await (await ask("/about/", `pr-13.${PREVIEW}`)).text()).toBe("about");
        expect(await (await ask("/", `pr-13.${PREVIEW}`)).text()).toBe("thirteen");
        expect(await (await ask("/", LIVE)).text(), "the live site is what it was").toBe("live");
    });

    test("test_a_pull_request_without_a_preview_answers_not_found", async () => {
        const response = await ask("/", `pr-99.${PREVIEW}`);
        expect(response.status).toBe(404);
        expect(response.headers.get("X-Robots-Tag")).toContain("noindex");
    });

    test("test_a_preview_is_reachable_only_at_a_preview_name", async () => {
        await publish(live(), { version: stamp(), files: pages("live") });
        await publish(pull(12), { version: stamp(), files: pages("twelve") });
        // A pull request in front of the name of a live site, the preview host without one, and names that are not a pull request.
        for (const host of [
            `pr-12.${LIVE}`,
            PREVIEW,
            `main.${PREVIEW}`,
            `pr-0.${PREVIEW}`,
            `pr-12x.${PREVIEW}`,
            `pr-12.other.${PREVIEW}`,
        ]) {
            expect((await ask("/", host)).status, host).toBe(404);
        }
        expect(await (await ask("/", LIVE)).text()).toBe("live");
    });

    test("test_a_preview_entry_never_serves_as_a_live_name", async () => {
        await env.SITES.put("decoy.example", JSON.stringify({ binding: "SITE_COCREIAMO_WWW_PREVIEW", preview: true }));
        await publish(pull(1), { version: stamp(), files: pages("one") });
        expect((await ask("/", "decoy.example")).status).toBe(404);
    });

    test("test_a_preview_is_never_indexed", async () => {
        await publish(pull(12), { version: stamp(), files: pages("twelve") });
        for (const path of ["/", "/about", "/nope/"]) {
            const response = await ask(path, `pr-12.${PREVIEW}`);
            expect(response.headers.get("X-Robots-Tag"), path).toBe("noindex, nofollow");
        }
        await publish(live(), { version: stamp(), files: pages("live") });
        expect((await ask("/", LIVE)).headers.get("X-Robots-Tag"), "the live site is not marked").toBeNull();
    });

    test("test_a_preview_expires", async () => {
        await publish(pull(12), { version: stamp(13 * DAY), files: pages("old") });
        await publish(pull(13), { version: stamp(15 * DAY), files: pages("older") });
        await publish(pull(14), { version: "v1", files: pages("unnamed") });
        expect((await ask("/", `pr-12.${PREVIEW}`)).status, "inside the time").toBe(200);
        for (const number of [13, 14]) {
            const response = await ask("/", `pr-${number}.${PREVIEW}`);
            expect(response.status, String(number)).toBe(410);
            expect(response.headers.get("X-Robots-Tag")).toContain("noindex");
        }
    });

    test("test_a_publication_under_a_prefix_touches_nothing_else", async () => {
        await publish(pull(1), { version: stamp(), files: pages("one") });
        await publish(pull(2), { version: stamp(), files: pages("two") });
        const keys = await previews().list("");
        expect(keys.every((key) => key.startsWith("pr-1/") || key.startsWith("pr-2/"))).toBe(true);
        expect(await live().list("")).toEqual([]);
        expect(await pull(1).get("current.json")).toContain("version");
    });

    test("test_old_versions_of_a_preview_are_removed_under_its_prefix_alone", async () => {
        for (let n = 0; n < 7; n++) await publish(pull(1), { version: stamp((7 - n) * 1000), files: pages("one") });
        await publish(pull(2), { version: stamp(), files: pages("two") });
        const own = await pull(1).list("versions/");
        expect(new Set(own.map((key) => key.split("/")[1])).size).toBe(5);
        expect((await pull(2).list("")).length).toBeGreaterThan(0);
    });
});

describe("the name of a preview", () => {
    test("test_a_preview_name_is_a_pull_request_number_and_a_host", () => {
        expect(previewName("pr-7.preview.example.com")).toEqual({ number: "7", host: "preview.example.com" });
        for (const name of ["pr-7", "pr-.a.b", "pr-07.a.b", "pr-1234567890.a.b", "x.a.b", ".a", "PR-1.a.b"]) {
            expect(previewName(name), name).toBeNull();
        }
        expect(publishedAt("2026-12-01T10-23-20Z")).toBe(Date.parse("2026-12-01T10:23:20Z"));
        expect(publishedAt("v1")).toBeNull();
        expect(publishedAt("2026-13-45T10-23-20Z")).toBeNull();
    });
});
