// The preview of a pull request (ADR 0002): served at pr-N.<preview host> alone, never indexed, refused
// once older than the days its entry of the list states, and published only from the default branch.
import { env, SELF } from "cloudflare:test";
import { beforeEach, describe, expect, test } from "vitest";

import { fitness, verifies } from "../../../shared/core/src/testing.ts";
import { previewName, previewPrefix, publishedAt } from "../src/layout.ts";
import { previewRefusals, previewRun, type RunContext } from "../src/preview.ts";
import { prefixed, publish } from "../src/publish.ts";
import { filesOf, storeOf } from "./store.ts";

const LIVE = "cocreiamo.com";
const PREVIEW = "preview.cocreiamo.com";
// A bucket the tests bind for themselves (vitest.config.ts): the real binding is named in the list of the sites.
const PREVIEWS = "PREVIEWS_UNDER_TEST";
const DAYS = 14;
const DAY = 86_400_000;
const live = () => storeOf(env.SITE_COCREIAMO_WWW);
const previews = () => storeOf((env as unknown as Record<string, R2Bucket>)[PREVIEWS] as R2Bucket);
const pull = (number: number) => prefixed(previews(), previewPrefix(number));
const stamp = (ago = 0) =>
    new Date(Date.now() - ago)
        .toISOString()
        .replace(/\.\d+Z$/, "Z")
        .replaceAll(":", "-");
const pages = (home: string) => filesOf({ "index.html": home, "about/index.html": "about", "404.html": "lost" });

type Ask = (host: string, path?: string) => Promise<Response>;
const ask: Ask = (host, path = "/") => SELF.fetch(`https://${host}${path}`, { redirect: "manual" });

beforeEach(async () => {
    await env.SITES.put(LIVE, JSON.stringify({ binding: "SITE_COCREIAMO_WWW" }));
    await env.SITES.put(PREVIEW, JSON.stringify({ binding: PREVIEWS, preview: true, days: DAYS }));
    await env.SITES.delete("decoy.example");
    for (const bucket of [live(), previews()]) await bucket.remove(await bucket.list(""));
});

// What a server must answer once the live site and the preview of pull request 12 are published.
async function previewNameViolations(asking: Ask): Promise<string[]> {
    const out: string[] = [];
    if ((await (await asking(`pr-12.${PREVIEW}`)).text()) !== "twelve") out.push("the preview is not served at its name");
    if ((await (await asking(LIVE)).text()) !== "live") out.push("the live name does not serve the live site");
    for (const host of [
        `pr-12.${LIVE}`,
        PREVIEW,
        `main.${PREVIEW}`,
        `pr-0.${PREVIEW}`,
        `pr-012.${PREVIEW}`,
        `pr-12x.${PREVIEW}`,
        `pr-12.other.${PREVIEW}`,
        "decoy.example",
    ]) {
        const response = await asking(host);
        if (response.status !== 404 || (await response.text()) === "twelve") out.push(`${host} answers what is not its own`);
    }
    return out;
}

async function indexingViolations(asking: Ask): Promise<string[]> {
    const out: string[] = [];
    for (const [host, path] of [
        [`pr-12.${PREVIEW}`, "/"],
        [`pr-12.${PREVIEW}`, "/about"],
        [`pr-12.${PREVIEW}`, "/nope/"],
        [`pr-99.${PREVIEW}`, "/"],
        [`pr-13.${PREVIEW}`, "/"],
    ] as const) {
        if ((await asking(host, path)).headers.get("X-Robots-Tag") !== "noindex, nofollow") out.push(`${host}${path} may be indexed`);
    }
    if ((await asking(LIVE)).headers.get("X-Robots-Tag") !== null) out.push("the live site is marked as not to be indexed");
    return out;
}

async function expiryViolations(asking: Ask): Promise<string[]> {
    const out: string[] = [];
    if ((await asking(`pr-12.${PREVIEW}`)).status !== 200) out.push("a preview within its days is not served");
    for (const number of [13, 14]) {
        if ((await asking(`pr-${number}.${PREVIEW}`)).status !== 410) out.push(`pr-${number} is served past its days or with no time`);
    }
    return out;
}

describe("a preview of a pull request", () => {
    const published = async () => {
        await publish(live(), { version: stamp(), files: pages("live") });
        await publish(pull(12), { version: stamp(), files: pages("twelve") });
        await env.SITES.put("decoy.example", JSON.stringify({ binding: PREVIEWS, preview: true, days: DAYS }));
    };

    verifies(
        "aPreviewAnswersOnlyAtAPreviewName",
        async () => {
            await published();
            expect(await previewNameViolations(ask)).toEqual([]);
        },
        // A server that serves the preview at every name.
        async () => {
            await published();
            expect(await previewNameViolations(() => ask(`pr-12.${PREVIEW}`))).not.toEqual([]);
        },
    );

    const aged = async () => {
        await publish(live(), { version: stamp(), files: pages("live") });
        await publish(pull(12), { version: stamp((DAYS - 1) * DAY), files: pages("twelve") });
        await publish(pull(13), { version: stamp((DAYS + 1) * DAY), files: pages("older") });
        await publish(pull(14), { version: "v1", files: pages("unnamed") });
    };

    verifies(
        "aPreviewIsNeverIndexed",
        async () => {
            await aged();
            expect(await indexingViolations(ask)).toEqual([]);
        },
        // A server that drops the mark.
        async () => {
            await aged();
            const careless: Ask = async (host, path) => {
                const response = await ask(host, path);
                const out = new Response(response.body, response);
                out.headers.delete("X-Robots-Tag");
                return out;
            };
            expect(await indexingViolations(careless)).not.toEqual([]);
        },
    );

    verifies(
        "aPreviewExpires",
        async () => {
            await aged();
            expect(await expiryViolations(ask)).toEqual([]);
        },
        // A server that never looks at the age: every preview answers as the young one does.
        async () => {
            await aged();
            expect(await expiryViolations(() => ask(`pr-12.${PREVIEW}`))).not.toEqual([]);
        },
    );

    test("test_a_preview_answers_only_at_a_preview_name_from_its_own_prefix", async () => {
        await publish(pull(1), { version: stamp(), files: pages("one") });
        for (let n = 0; n < 7; n++) await publish(pull(2), { version: stamp((7 - n) * 1000), files: pages("two") });
        const keys = await previews().list("");
        expect(keys.every((key) => key.startsWith("pr-1/") || key.startsWith("pr-2/"))).toBe(true);
        expect(await live().list("")).toEqual([]);
        expect(new Set((await pull(2).list("versions/")).map((key) => key.split("/")[1])).size).toBe(5);
        expect((await pull(1).list("versions/")).length).toBeGreaterThan(0);
    });

    test("test_a_preview_answers_only_at_a_preview_name_read_strictly", () => {
        expect(previewName("pr-7.preview.example.com")).toEqual({ number: 7, host: "preview.example.com" });
        for (const name of ["pr-7", "pr-.a.b", "pr-07.a.b", "pr-1234567890.a.b", "x.a.b", ".a", "PR-1.a.b"])
            expect(previewName(name), name).toBeNull();
    });

    test("test_a_preview_expires_by_the_time_its_version_names", () => {
        expect(publishedAt("2026-12-01T10-23-20Z")).toBe(Date.parse("2026-12-01T10:23:20Z"));
        expect(publishedAt("v1")).toBeNull();
        expect(publishedAt("2026-13-45T10-23-20Z")).toBeNull();
    });
});

describe("who publishes a preview", () => {
    const event = (overrides: { conclusion?: string; event?: string; head?: string; number?: unknown } = {}) => ({
        repository: { full_name: "cocreiamo/cocreiamo", default_branch: "main" },
        workflow_run: {
            conclusion: overrides.conclusion ?? "success",
            event: overrides.event ?? "pull_request",
            head_repository: { full_name: overrides.head ?? "cocreiamo/cocreiamo" },
            pull_requests: "number" in overrides ? [{ number: overrides.number }] : [{ number: 12 }],
        },
    });
    const run = (over: Partial<RunContext> = {}, payload: unknown = event()): RunContext => ({
        eventName: "workflow_run",
        ref: "refs/heads/main",
        repository: "cocreiamo/cocreiamo",
        event: payload,
        ...over,
    });

    fitness("aPreviewIsPublishedOnlyByTheDefaultBranch", {
        check: previewRefusals,
        conforming: run(),
        violating: {
            input: run({ eventName: "pull_request", ref: "refs/pull/12/merge" }, event({ event: "push", number: "12; rm -rf /" })),
            violations: [
                "the run was started by pull_request, not by the end of a build (workflow_run)",
                "the run is on refs/pull/12/merge, not on the default branch refs/heads/main",
                "the build was started by push, not by a pull request",
                "the number of the pull request is not a plain integer",
            ],
        },
    });

    test("test_a_preview_is_published_only_by_the_default_branch_for_its_own_builds", () => {
        expect(previewRun(run())).toEqual({ publish: 12 });
        expect(previewRun(run({}, event({ head: "someone/fork" })))).toHaveProperty("skip");
        expect(previewRun(run({}, event({ conclusion: "failure" })))).toHaveProperty("skip");
        expect(() => previewRun(run({ ref: "refs/heads/feature" }))).toThrow(/default branch/);
        for (const number of [0, -1, 1.5, "7", 1e10]) expect(previewRefusals(run({}, event({ number })))).toHaveLength(1);
    });
});
