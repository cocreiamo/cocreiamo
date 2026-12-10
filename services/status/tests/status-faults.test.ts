import { env } from "cloudflare:test";
import { beforeEach, describe, expect, test, vi } from "vitest";

import { worker } from "../src/index.ts";
import { consume, schedule } from "../src/monitor.ts";
import { listSites, siteOfRepository } from "../src/sites.ts";
import type { Check, Keys } from "../src/types.d.ts";
import { keys, token } from "./tokens.ts";

const SITE = "cocreiamo.com";
const DAY = 86_400;

beforeEach(async () => {
    await env.DB.batch(["configs", "state", "events", "runs"].map((table) => env.DB.prepare(`DELETE FROM ${table}`)));
    await env.SITES.put(SITE, "{}", { metadata: { repository: "cocreiamo/cocreiamo-www", binding: "SITE_X", status: true } });
});

/** A queue that takes what it is sent. */
const queue = { sendBatch: async () => {} } as unknown as Queue;

describe("the keys of the hosting platform", () => {
    /** A key source that cannot be reached: a fault of the network, not of the token. */
    const unreachable = (async () => {
        throw new TypeError("fetch failed");
    }) as unknown as Keys;

    const configure = (settings = {}) =>
        token(env.AUDIENCE).then((bearer) =>
            worker(unreachable).fetch(
                new Request(`https://status.${SITE}/config`, {
                    method: "POST",
                    headers: { Authorization: `Bearer ${bearer}` },
                    body: "{}",
                }),
                { ...env, ...settings } as Env,
            ),
        );

    test("test_a_fault_of_the_network_is_not_answered_as_a_bad_token", async () => {
        // It is thrown, and the platform answers 500: a 401 would tell the publisher its token is bad.
        await expect(configure()).rejects.toThrow(TypeError);
    });

    test("test_a_fault_of_the_network_is_not_answered_as_a_bad_token_detects_violation", async () => {
        // A token that the keys do refuse is answered 401: the two faults stay apart.
        const response = await worker(keys).fetch(
            new Request(`https://status.${SITE}/config`, { method: "POST", headers: { Authorization: "Bearer x.y.z" }, body: "{}" }),
            env,
        );
        expect(response.status).toBe(401);
    });
});

describe("configuration of the service", () => {
    test("test_a_service_without_its_audience_refuses_every_configuration", async () => {
        const bearer = await token(env.AUDIENCE);
        const ask = (settings = {}) =>
            worker(keys).fetch(
                new Request(`https://status.${SITE}/config`, {
                    method: "POST",
                    headers: { Authorization: `Bearer ${bearer}` },
                    body: "{}",
                }),
                { ...env, ...settings } as Env,
            );
        expect((await ask()).status).toBe(204);
        for (const AUDIENCE of [undefined, ""]) {
            const response = await ask({ AUDIENCE });
            expect(response.status, String(AUDIENCE)).toBe(500);
            expect(await response.json()).toEqual({ error: "not_configured" });
        }
    });
});

/** Checks of one address, as the schedule makes them. */
const checks = (count: number): Check[] => Array.from({ length: count }, (_, at) => ({ host: SITE, path: `/${at}`, expect: 200 }));

describe("the checks", () => {
    test("test_at_most_six_addresses_are_fetched_at_once", async () => {
        let running = 0;
        let most = 0;
        const fetcher = vi.fn(async () => {
            running += 1;
            most = Math.max(most, running);
            // Yields, so that every lane the consumer opened is in flight together.
            await new Promise((resolve) => setTimeout(resolve, 5));
            running -= 1;
            return new Response("", { status: 200 });
        });
        const message = { id: "1", timestamp: new Date(), attempts: 1, body: { checks: checks(30) }, ack: vi.fn(), retry: vi.fn() };
        const batch = { queue: "q", messages: [message] } as unknown as MessageBatch<{ checks: Check[] }>;
        await consume(batch, env, fetcher as unknown as typeof fetch);
        expect(fetcher).toHaveBeenCalledTimes(30);
        expect(most).toBe(6);
        expect(message.ack).toHaveBeenCalledOnce();
    });

    test("test_a_run_is_forgotten_after_exactly_a_day", async () => {
        const now = 10 * DAY;
        await env.DB.batch([now - DAY - 1, now - DAY, now - 1].map((at) => env.DB.prepare("INSERT INTO runs (at) VALUES (?)").bind(at)));
        await schedule({ ...env, CHECKS: queue }, now);
        const kept = (await env.DB.prepare("SELECT at FROM runs ORDER BY at").all()).results.map((row) => row.at);
        expect(kept).toEqual([now - DAY, now - 1, now]);
    });
});

const entry = (repository: string) => ({ repository, binding: "B", status: true });

describe("the list of sites", () => {
    test("test_the_list_is_read_page_after_page_until_it_is_complete", async () => {
        const pages = [
            { keys: [{ name: "a.example", metadata: entry("o/a") }], list_complete: false, cursor: "next-1" },
            {
                keys: [
                    { name: "b.example", metadata: entry("o/b") },
                    { name: "off.example", metadata: { ...entry("o/off"), status: false } },
                ],
                list_complete: false,
                cursor: "next-2",
            },
            { keys: [{ name: "c.example", metadata: entry("o/c") }], list_complete: true },
        ];
        const cursors: (string | undefined)[] = [];
        const SITES = {
            list: async (options: { cursor?: string }) => {
                cursors.push(options.cursor);
                return pages[cursors.length - 1];
            },
        };
        const sites = await listSites({ SITES } as unknown as Env);
        expect([...sites.keys()]).toEqual(["a.example", "b.example", "c.example"]);
        expect(cursors).toEqual([undefined, "next-1", "next-2"]);
    });

    test("test_a_repository_that_two_sites_name_configures_none", () => {
        const sites = new Map([
            ["one.example", entry("o/shared")],
            ["two.example", entry("o/shared")],
            ["three.example", entry("o/alone")],
        ]);
        expect(siteOfRepository(sites, "o/shared")).toBeNull();
        expect(siteOfRepository(sites, "o/alone")).toBe("three.example");
        expect(siteOfRepository(sites, "o/none")).toBeNull();
        expect(siteOfRepository(sites, 7)).toBeNull();
    });
});
