import { env } from "cloudflare:test";
import { beforeEach, describe, expect, test, vi } from "vitest";

import { statusOf, STALE_AFTER_SECONDS } from "../src/history.js";
import { worker } from "../src/index.js";
import { render } from "../src/page.js";
import { keys } from "./tokens.js";

const SITE = "cocreiamo.com";
const NOW = 1_800_000_000;
const BEAT = "https://hc-ping.com/0a1b2c3d-4e5f";

beforeEach(async () => {
    await env.DB.batch(["configs", "state", "events", "runs"].map((table) => env.DB.prepare(`DELETE FROM ${table}`)));
    const entry = { repository: "cocreiamo/cocreiamo-www", binding: "SITE_X", status: true };
    await env.SITES.put(SITE, JSON.stringify(entry), { metadata: entry });
});

/** A site that was seen up a day ago, and whose last run of the schedule was this long ago. @param {number | null} age seconds */
async function seen(age) {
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
    const found = /attribute maxCheckAgeSeconds : ISQ::DurationValue = (\d+) \[(SI::s)\];/.exec(/** @type {any} */ (env).MODEL_STALENESS);
    return { value: Number(found?.[1]), unit: found?.[2] };
}

/** What a page says wrongly: "up" for a site whose last run is older than the limit. @param {import("../src/types").Status} status @param {number} limit */
function staleFault(status, limit) {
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
        expect(edge.paths[0].up).toBe(true);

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
        const wrong = { ...stale, overall: /** @type {const} */ ("up"), paths: stale.paths.map((entry) => ({ ...entry, up: true })) };
        expect(staleFault(wrong, STALE_AFTER_SECONDS)).toMatch(/says up/);
        expect(staleFault({ ...wrong, checkedAt: null }, STALE_AFTER_SECONDS)).toMatch(/says up/);
        expect(staleFault({ ...wrong, checkedAt: NOW - 60 }, STALE_AFTER_SECONDS)).toBeNull();
    });
});

describe("a schedule that tells it is alive", () => {
    /** Runs the schedule of the Worker with this fetcher; the queue is this one. @param {Record<string, unknown>} settings @param {(input: any) => Promise<Response>} fetcher @param {Queue} [queue] */
    const run = (settings, fetcher, queue = /** @type {Queue} */ (/** @type {unknown} */ ({ sendBatch: async () => {} }))) =>
        worker(keys, /** @type {typeof fetch} */ (/** @type {unknown} */ (fetcher))).scheduled(
            /** @type {ScheduledController} */ (/** @type {unknown} */ ({ scheduledTime: NOW * 1000 })),
            /** @type {Env} */ ({ ...env, CHECKS: queue, ...settings }),
        );

    /**
     * Whether a schedule calls the heartbeat once, after its run is written,
     * and not at all when its queue fails.
     *
     * @param {(settings: Record<string, any>, fetcher: (input: any) => Promise<Response>) => Promise<unknown>} scheduled
     */
    async function tellsOnlyAfterTheRun(scheduled) {
        /** @type {{ url: string, runs: unknown }[]} */
        const calls = [];
        const fetcher = async (/** @type {any} */ input) => {
            calls.push({ url: String(input), runs: (await env.DB.prepare("SELECT COUNT(*) AS n FROM runs").first())?.n });
            return new Response("OK");
        };
        await scheduled({ HEARTBEAT_URL: BEAT }, fetcher);
        const afterOne = calls.length;
        await scheduled({ HEARTBEAT_URL: BEAT, CHECKS: { sendBatch: () => Promise.reject(new Error("queue down")) } }, fetcher).catch(
            () => {},
        );
        return afterOne === 1 && calls.length === 1 && calls[0].runs === 1 && calls[0].url === BEAT;
    }

    test("test_a_run_tells_the_heartbeat_when_it_has_ended", async () => {
        await env.DB.prepare("DELETE FROM runs").run();
        expect(await tellsOnlyAfterTheRun((settings, fetcher) => run(settings, fetcher, settings.CHECKS))).toBe(true);

        const calls = /** @type {string[]} */ ([]);
        const fetcher = async (/** @type {any} */ input) => {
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
        const early = async (/** @type {Record<string, any>} */ settings, /** @type {(input: any) => Promise<Response>} */ fetcher) => {
            await fetcher(settings.HEARTBEAT_URL);
            await settings.CHECKS?.sendBatch([]);
        };
        expect(await tellsOnlyAfterTheRun(early)).toBe(false);
    });
});
