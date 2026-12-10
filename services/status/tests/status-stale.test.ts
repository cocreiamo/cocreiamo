import { env } from "cloudflare:test";
import { beforeEach, describe, expect, test, vi } from "vitest";

import { statusOf, STALE_AFTER_SECONDS } from "../src/history.ts";
import { worker } from "../src/index.ts";
import { render } from "../src/page.ts";
import type { Status } from "../src/types.d.ts";
import { keys } from "./tokens.ts";

const SITE = "cocreiamo.com";
const NOW = 1_800_000_000;
const BEAT = "https://hc-ping.com/0a1b2c3d-4e5f";

beforeEach(async () => {
    await env.DB.batch(["configs", "state", "events", "runs"].map((table) => env.DB.prepare(`DELETE FROM ${table}`)));
    const entry = { repository: "cocreiamo/cocreiamo-www", binding: "SITE_X", status: true };
    await env.SITES.put(SITE, JSON.stringify(entry), { metadata: entry });
});

/** What the Worker calls instead of the network. */
type Fetcher = (input: RequestInfo | URL) => Promise<Response>;
/** The settings the schedule of a test runs with, over those of the environment. */
interface Settings {
    HEARTBEAT_URL?: string | undefined;
    CHECKS?: { sendBatch: (messages: unknown[]) => Promise<unknown> };
}

/** A site that was seen up a day ago, and whose last run of the schedule was this long ago, in seconds. */
async function seen(age: number | null): Promise<void> {
    await env.DB.batch([
        env.DB.prepare("INSERT INTO state (host, path, up, since) VALUES (?, '/', 1, ?)").bind(SITE, NOW - 86_400),
        env.DB.prepare("INSERT INTO events (host, path, up, at, status_code, reason) VALUES (?, '/', 1, ?, 200, NULL)").bind(
            SITE,
            NOW - 86_400,
        ),
        ...(age === null ? [] : [env.DB.prepare("INSERT INTO runs (at) VALUES (?)").bind(NOW - age)]),
    ]);
}

/** The model's threshold and its unit, read from the text of the requirement that the configuration of the tests carries. */
function modelThreshold() {
    const found = /attribute maxCheckAgeSeconds : ISQ::DurationValue = (\d+) \[(SI::s)\];/.exec(env.MODEL_STALENESS);
    return { value: Number(found?.[1]), unit: found?.[2] };
}

/** What a page says wrongly: "up" for a site whose last run is older than the limit. */
function staleFault(status: Status, limit: number): string | null {
    const age = status.checkedAt === null ? Infinity : NOW - status.checkedAt;
    if (age <= limit) return null;
    const saysUp = status.overall === "up" || status.paths.some((entry) => entry.up === true);
    return saysUp ? `says up with a last run ${age} s old` : null;
}

describe("a page that does not know", () => {
    test("test_the_page_says_when_the_checks_have_stopped", async () => {
        expect(modelThreshold()).toEqual({ value: STALE_AFTER_SECONDS, unit: "SI::s" });

        await seen(STALE_AFTER_SECONDS);
        const edge = await statusOf(env, SITE, NOW);
        expect(edge.overall, "exactly at the threshold the run is still fresh").toBe("up");
        expect(edge.paths[0]?.up).toBe(true);

        const stale = await statusOf(env, SITE, NOW + 1);
        expect(stale.overall).toBe("stale");
        expect(stale.paths.map((entry) => entry.up)).toEqual([null]);
        expect(stale.checkedAt).toBe(NOW - STALE_AFTER_SECONDS);
        expect(staleFault({ ...stale }, STALE_AFTER_SECONDS)).toBeNull();

        const html = render(stale);
        expect(html).not.toContain("All addresses are up");
        expect(html).toContain("have stopped");
        expect(html).toContain("not checked");
        expect(html).toContain("Last checked");

        // The Worker serves the same, to a visitor and to a reader of the data.
        vi.useFakeTimers({ now: (NOW + 1) * 1000, toFake: ["Date"] });
        try {
            const served = worker(keys);
            const json = await (await served.fetch(new Request(`https://status.${SITE}/status.json`), env)).json();
            expect(json).toMatchObject({ overall: "stale", checkedAt: NOW - STALE_AFTER_SECONDS });
            const page = await (await served.fetch(new Request(`https://status.${SITE}/`), env)).text();
            expect(page).not.toContain("All addresses are up");
        } finally {
            vi.useRealTimers();
        }
    });

    test("test_the_page_says_when_the_checks_have_stopped_without_any_run", async () => {
        await seen(null);
        const status = await statusOf(env, SITE, NOW);
        expect(status.overall).toBe("stale");
        expect(status.checkedAt).toBeNull();
        expect(render(status)).not.toContain("All addresses are up");
    });

    test("test_the_page_says_when_the_checks_have_stopped_detects_violation", async () => {
        // A page that kept saying "up" over an old run is what the check must refuse.
        await seen(STALE_AFTER_SECONDS + 1);
        const stale = await statusOf(env, SITE, NOW);
        const wrong = { ...stale, overall: "up" as const, paths: stale.paths.map((entry) => ({ ...entry, up: true })) };
        expect(staleFault(wrong, STALE_AFTER_SECONDS)).toMatch(/says up/);
        expect(staleFault({ ...wrong, checkedAt: null }, STALE_AFTER_SECONDS)).toMatch(/says up/);
        expect(staleFault({ ...wrong, checkedAt: NOW - 60 }, STALE_AFTER_SECONDS)).toBeNull();
    });
});

/** Runs the schedule of the Worker with this fetcher; the queue is this one. */
const run = (settings: Settings, fetcher: Fetcher, queue: unknown = { sendBatch: async () => {} }) =>
    worker(keys, fetcher as unknown as typeof fetch).scheduled(
        { scheduledTime: NOW * 1000 } as unknown as ScheduledController,
        { ...env, CHECKS: queue, ...settings } as unknown as Env,
    );

/**
 * Whether a schedule calls the heartbeat once, after its run is written,
 * and not at all when its queue fails.
 */
async function tellsOnlyAfterTheRun(scheduled: (settings: Settings, fetcher: Fetcher) => Promise<unknown>): Promise<boolean> {
    const calls: { url: string; runs: unknown }[] = [];
    const fetcher: Fetcher = async (input) => {
        calls.push({ url: String(input), runs: (await env.DB.prepare("SELECT COUNT(*) AS n FROM runs").first())?.n });
        return new Response("OK");
    };
    await scheduled({ HEARTBEAT_URL: BEAT }, fetcher);
    const afterOne = calls.length;
    await scheduled({ HEARTBEAT_URL: BEAT, CHECKS: { sendBatch: () => Promise.reject(new Error("queue down")) } }, fetcher).catch(() => {});
    return afterOne === 1 && calls.length === 1 && calls[0]?.runs === 1 && calls[0]?.url === BEAT;
}

/** A schedule that tells first and calls the queue after: the fault the check must see. */
const early = async (settings: Settings, fetcher: Fetcher): Promise<void> => {
    await fetcher(settings.HEARTBEAT_URL ?? "");
    await settings.CHECKS?.sendBatch([]);
};

describe("a schedule that tells it is alive", () => {
    test("test_a_run_tells_the_heartbeat_when_it_has_ended", async () => {
        await env.DB.prepare("DELETE FROM runs").run();
        expect(await tellsOnlyAfterTheRun((settings, fetcher) => run(settings, fetcher, settings.CHECKS))).toBe(true);

        const calls: string[] = [];
        const fetcher: Fetcher = async (input) => {
            calls.push(String(input));
            return new Response("OK");
        };
        // No address: nothing is called, the run still ends.
        await run({ HEARTBEAT_URL: undefined }, fetcher);
        // An address that is not the service's is never called.
        for (const other of [
            "http://hc-ping.com/0a1b",
            "https://example.org/0a1b",
            "https://hc-ping.com/0a1b?x=1",
            "https://hc-ping.com.evil.test/0a1b",
        ])
            await run({ HEARTBEAT_URL: other }, fetcher);
        expect(calls).toEqual([]);
        // A heartbeat that cannot be reached does not fail the run.
        await expect(run({ HEARTBEAT_URL: BEAT }, () => Promise.reject(new TypeError("network")))).resolves.toBeUndefined();
        await expect(run({ HEARTBEAT_URL: BEAT }, async () => new Response("", { status: 500 }))).resolves.toBeUndefined();
    });

    test("test_a_run_tells_the_heartbeat_when_it_has_ended_detects_violation", async () => {
        // A schedule that tells first, or tells while its queue is down, is the fault the check must see.
        await env.DB.prepare("DELETE FROM runs").run();
        expect(await tellsOnlyAfterTheRun(early)).toBe(false);
    });
});
