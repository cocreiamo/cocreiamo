import { env, SELF } from "cloudflare:test";
import { beforeEach, describe, expect, test, vi } from "vitest";

import { dailyUptime } from "../src/history.js";
import { worker } from "../src/index.js";
import { CHECKS_PER_MESSAGE, check, schedule, TIMEOUT_MS, USER_AGENT } from "../src/monitor.js";
import { good, ISSUER, keys, strangerKey, token, tokenSignedWithPublicKey, unsignedToken } from "./tokens.js";

const SITE = "cocreiamo.com";
const PAGE = `https://status.${SITE}/`;
const DAY = 86_400;

/** One site of the platform's list, as its pipeline writes it. @param {string} repository @param {boolean} status */
const site = (repository, status) => {
    const binding = `SITE_${repository.split("/")[1].toUpperCase().replaceAll("-", "_")}`;
    return {
        value: { repository, bucket: `site-${repository.split("/")[1]}`, binding, status },
        metadata: { repository, binding, status },
    };
};

/** Writes these sites into the list, by the name each answers at. @param {Record<string, ReturnType<typeof site>>} sites */
async function seed(sites) {
    await Promise.all(
        Object.entries(sites).map(([host, entry]) => env.SITES.put(host, JSON.stringify(entry.value), { metadata: entry.metadata })),
    );
}

// The storage of the tests is not emptied between tests: each starts from
// empty tables and the list of two watched sites and one that is not.
beforeEach(async () => {
    await env.DB.batch(["configs", "state", "events", "runs"].map((table) => env.DB.prepare(`DELETE FROM ${table}`)));
    for (let cursor, page; !page?.list_complete; cursor = page.cursor) {
        page = await env.SITES.list({ cursor });
        await Promise.all(page.keys.map((key) => env.SITES.delete(key.name)));
        if (page.list_complete) break;
    }
    await seed({
        "cocreiamo.com": site("cocreiamo/cocreiamo-www", true),
        "mellow-river.example": site("cocreiamo/mellow-river-www", true),
        "roadmap.cocreiamo.com": site("cocreiamo/anima", false),
    });
});

/** A site that answers every request with this status. @param {number} status */
const answering = (status) => vi.fn(async () => new Response("", { status }));

/** @param {typeof fetch} fetcher */
const service = (fetcher = answering(200)) => worker(keys, fetcher);

/** A queue that keeps what it is sent. */
function fakeQueue() {
    /** @type {any[]} */
    const sent = [];
    return {
        sent,
        queue: /** @type {Queue} */ (
            /** @type {unknown} */ ({ sendBatch: async (/** @type {any[]} */ messages) => void sent.push(...messages) })
        ),
    };
}

/** One message of checks, with what the consumer did to it. @param {import("../src/types").Check[]} checks */
function batchOf(checks) {
    const message = { id: "1", timestamp: new Date(), attempts: 1, body: { checks }, ack: vi.fn(), retry: vi.fn() };
    return {
        message,
        batch: /** @type {MessageBatch<{ checks: import("../src/types").Check[] }>} */ (
            /** @type {unknown} */ ({ queue: "status-checks", messages: [message], ackAll() {}, retryAll() {} })
        ),
    };
}

/** Runs the consumer over these checks, with a site answering as told. @param {import("../src/types").Check[]} checks @param {typeof fetch} fetcher @param {Env} [settings] */
async function consume(checks, fetcher, settings = env) {
    const { message, batch } = batchOf(checks);
    await service(fetcher).queue(batch, settings);
    return message;
}

const HOME = { host: SITE, path: "/", expect: 200 };

/** The schedule has just run, so that the page does not say that the checks have stopped. */
const ranJustNow = () =>
    env.DB.prepare("INSERT INTO runs (at) VALUES (?)")
        .bind(Math.floor(Date.now() / 1000))
        .run();

/** @param {string} query @param {unknown[]} [values] */
const rows = async (query, values = []) =>
    (
        await env.DB.prepare(query)
            .bind(...values)
            .all()
    ).results;

/** @param {Record<string, unknown>} [claims] @param {Parameters<typeof token>[2]} [how] */
const sign = (claims, how) => token(env.AUDIENCE, claims, how);

/** Sends a configuration as every publication does, to the one fixed address. @param {string | null} bearer @param {unknown} body */
const configure = (bearer, body) =>
    service().fetch(
        new Request("https://status.cocreiamo.com/config", {
            method: "POST",
            headers: { ...(bearer === null ? {} : { Authorization: `Bearer ${bearer}` }), "Content-Type": "application/json" },
            body: typeof body === "string" ? body : JSON.stringify(body),
        }),
        env,
    );

/** A token with these claims is refused, naming this claim, and nothing is stored. @param {Record<string, unknown>} claims @param {string} condition */
async function expectForbidden(claims, condition) {
    const response = await configure(await sign(claims), { paths: ["/x"] });
    const label = JSON.stringify(claims);
    expect(response.status, label).toBe(403);
    expect(await response.json(), label).toEqual({ error: "forbidden", condition });
    expect(await rows("SELECT * FROM configs"), label).toEqual([]);
}

describe("watching", () => {
    test("test_every_site_scheduled", async () => {
        await env.DB.prepare("INSERT INTO configs (host, name, paths, expect, updated_at) VALUES (?, ?, ?, ?, 0)")
            .bind("mellow-river.example", "A site", JSON.stringify(["/", "/about/"]), 204)
            .run();
        const { sent, queue } = fakeQueue();
        const done = await schedule({ ...env, CHECKS: queue }, 1_000_000);
        const checks = sent.flatMap((message) => message.body.checks);
        expect(checks).toEqual([
            { host: "cocreiamo.com", path: "/", expect: 200 },
            { host: "mellow-river.example", path: "/", expect: 204 },
            { host: "mellow-river.example", path: "/about/", expect: 204 },
        ]);
        expect(done).toEqual({ checks: 3, messages: 1 });
        // The site not yet published is not on the list.
        expect(checks.some((each) => each.host.startsWith("roadmap."))).toBe(false);
        expect(await rows("SELECT at FROM runs")).toEqual([{ at: 1_000_000 }]);
        // The deployed Worker's schedule reaches the same function.
        expect(typeof service().scheduled).toBe("function");
    });

    test("test_checks_sent_by_hundreds", async () => {
        // More names than one read of the list gives: the list is read to its end.
        /** @type {Record<string, ReturnType<typeof site>>} */
        const many = {};
        for (let i = 0; i < 1100; i++) many[`site-${String(i).padStart(4, "0")}.example`] = site(`cocreiamo/site-${i}`, true);
        await seed(many);
        const { sent, queue } = fakeQueue();
        await schedule({ ...env, CHECKS: queue }, 1_000_000);
        const lengths = sent.map((message) => message.body.checks.length);
        expect(lengths.reduce((sum, length) => sum + length, 0)).toBe(1102);
        expect(lengths).toEqual([...Array(11).fill(100), 2]);
        expect(Math.max(...lengths)).toBeLessThanOrEqual(CHECKS_PER_MESSAGE);
        // Runs older than a day are forgotten; the last stays.
        await schedule({ ...env, CHECKS: queue }, 1_000_000 + 2 * DAY);
        expect(await rows("SELECT at FROM runs")).toEqual([{ at: 1_000_000 + 2 * DAY }]);
        // The many names are taken away here, within this test's own time.
        await Promise.all(Object.keys(many).map((host) => env.SITES.delete(host)));
    }, 60_000);

    test("test_site_up_only_with_expected_status", async () => {
        const fetcher = answering(200);
        expect(await check(HOME, fetcher)).toEqual({ up: true, statusCode: 200, reason: null });
        const [address, init] = /** @type {any} */ (fetcher.mock.calls[0]);
        expect(String(address)).toBe("https://cocreiamo.com/");
        expect(init.method).toBe("GET");
        expect(init.redirect).toBe("follow");
        expect(init.headers["User-Agent"]).toBe(USER_AGENT);
        expect(init.signal).toBeInstanceOf(AbortSignal);
        expect(await check(HOME, answering(503))).toEqual({ up: false, statusCode: 503, reason: "status 503, expected 200" });
        expect(await check({ ...HOME, expect: 204 }, answering(200))).toMatchObject({ up: false, statusCode: 200 });
        const timeout = vi.fn(async () => {
            throw new DOMException("timed out", "TimeoutError");
        });
        expect(await check(HOME, timeout)).toEqual({ up: false, statusCode: null, reason: `no answer within ${TIMEOUT_MS / 1000} s` });
        const unreachable = vi.fn(async () => {
            throw new TypeError("network");
        });
        expect(await check(HOME, unreachable)).toEqual({ up: false, statusCode: null, reason: "the address could not be reached" });
    });

    test("test_only_changes_stored", async () => {
        await consume([HOME], answering(200));
        await consume([HOME], answering(200));
        await consume([HOME], answering(200));
        expect(await rows("SELECT host, path, up FROM events")).toEqual([{ host: SITE, path: "/", up: 1 }]);
        expect(await rows("SELECT host, path, up FROM state")).toEqual([{ host: SITE, path: "/", up: 1 }]);
    });

    test("test_change_of_state_recorded", async () => {
        await consume([HOME], answering(500));
        await consume([HOME], answering(500));
        await consume([HOME], answering(200));
        expect(await rows("SELECT up, status_code, reason FROM events ORDER BY rowid")).toEqual([
            { up: 0, status_code: 500, reason: "status 500, expected 200" },
            { up: 1, status_code: 200, reason: null },
        ]);
        expect(await rows("SELECT up FROM state")).toEqual([{ up: 1 }]);
    });

    test("test_only_our_faults_retried", async () => {
        const down = await consume(
            [HOME],
            vi.fn(async () => {
                throw new TypeError("network");
            }),
        );
        expect(down.ack).toHaveBeenCalledOnce();
        expect(down.retry).not.toHaveBeenCalled();
        const broken = /** @type {Env} */ ({
            ...env,
            DB: /** @type {D1Database} */ (
                /** @type {unknown} */ ({
                    prepare: () => ({
                        bind: () => ({
                            first: async () => {
                                throw new Error("database");
                            },
                        }),
                    }),
                })
            ),
        });
        const failed = await consume([HOME], answering(200), broken);
        expect(failed.retry).toHaveBeenCalledOnce();
        expect(failed.ack).not.toHaveBeenCalled();
    });
});

describe("the page", () => {
    test("test_daily_uptime_from_changes", () => {
        const today = 100 * DAY;
        const now = today + DAY / 2;
        // Watched since two days ago; down for six hours yesterday, and for the last hour today.
        const events = [
            { path: "/", up: 1, at: today - 2 * DAY, status_code: 200, reason: null },
            { path: "/", up: 0, at: today - DAY + 6 * 3600, status_code: 500, reason: "status 500, expected 200" },
            { path: "/", up: 1, at: today - DAY + 12 * 3600, status_code: 200, reason: null },
            { path: "/", up: 0, at: now - 3600, status_code: null, reason: "no answer" },
        ];
        const days = dailyUptime(events, now, 4);
        expect(days.map((day) => day.percent)).toEqual([null, 100, 75, ((DAY / 2 - 3600) / (DAY / 2)) * 100]);
        expect(days[2].down).toBe(6 * 3600);
        expect(days.map((day) => day.day)).toEqual(["1970-04-08", "1970-04-09", "1970-04-10", "1970-04-11"]);
        expect(dailyUptime([], now, 2).every((day) => day.percent === null)).toBe(true);
    });

    test("test_page_for_watched_site_only", async () => {
        await consume([HOME], answering(200));
        await ranJustNow();
        const page = await service().fetch(new Request(PAGE), env);
        expect(page.status).toBe(200);
        expect(page.headers.get("Content-Type")).toBe("text/html; charset=utf-8");
        const html = await page.text();
        expect(html).toContain("Status of cocreiamo.com");
        expect(html).toContain("All addresses are up");
        expect((html.match(/<li class="/g) ?? []).length).toBe(90);
        for (const address of [
            "https://status.example.com/",
            "https://cocreiamo.com/",
            "https://status.roadmap.cocreiamo.com/",
            "https://status.status.cocreiamo.com/",
        ])
            expect((await service().fetch(new Request(address), env)).status, address).toBe(404);
        expect((await service().fetch(new Request(`${PAGE}nothing`), env)).status).toBe(404);
        expect((await service().fetch(new Request(PAGE, { method: "DELETE" }), env)).status).toBe(405);
        // The Worker as deployed answers the same way.
        expect((await SELF.fetch("https://status.example.com/")).status).toBe(404);
        expect((await SELF.fetch(PAGE)).status).toBe(200);
    });

    test("test_page_loads_nothing_from_elsewhere", async () => {
        const page = await service().fetch(new Request(PAGE), env);
        const csp = page.headers.get("Content-Security-Policy") ?? "";
        expect(csp).toContain("default-src 'none'");
        expect(csp).toContain("style-src 'self'");
        expect(csp).toContain("frame-ancestors 'none'");
        expect(csp).not.toContain("unsafe");
        const html = await page.text();
        expect(html).not.toMatch(/<script|<img|<iframe|style="|https?:\/\/(?!status)/i);
        const style = await service().fetch(new Request(`${PAGE}style.css`), env);
        expect(style.headers.get("Content-Type")).toBe("text/css; charset=utf-8");
        expect(await style.text()).toContain("prefers-color-scheme:dark");
    });

    test("test_page_shows_incidents", async () => {
        await env.DB.prepare("INSERT INTO configs (host, name, paths, expect, updated_at) VALUES (?, ?, ?, ?, 0)")
            .bind(SITE, "Cocreiamo <site>", JSON.stringify(["/"]), 200)
            .run();
        await consume([HOME], answering(200));
        await ranJustNow();
        await consume([HOME], answering(502));
        const html = await (await service().fetch(new Request(PAGE), env)).text();
        expect(html).toContain("Status of Cocreiamo &lt;site&gt;");
        expect(html).toContain("The site is down");
        expect(html).toContain("and still down: status 502, expected 200");
        expect(html).not.toContain("No incidents");
    });

    test("test_status_as_data", async () => {
        await consume([HOME], answering(200));
        await ranJustNow();
        const response = await service().fetch(new Request(`${PAGE}status.json`), env);
        expect(response.status).toBe(200);
        expect(response.headers.get("Access-Control-Allow-Origin")).toBe("*");
        const status = /** @type {import("../src/types").Status} */ (await response.json());
        expect(status).toMatchObject({ host: SITE, name: SITE, overall: "up", incidents: [] });
        expect(status.paths).toHaveLength(1);
        expect(status.paths[0]).toMatchObject({ path: "/", up: true });
        expect(status.paths[0].days).toHaveLength(90);
    });
});

describe("configuration", () => {
    test("test_token_signed_by_hosting_platform", async () => {
        expect((await configure(await sign(), {})).status).toBe(204);
        await env.DB.prepare("DELETE FROM configs").run();
        for (const [label, bearer] of [
            ["absent", null],
            ["stranger", await sign({}, { key: strangerKey })],
            ["unsigned", unsignedToken(env.AUDIENCE)],
            ["shared secret", await tokenSignedWithPublicKey(env.AUDIENCE)],
            ["not a token", "x.y.z"],
        ]) {
            const response = await configure(bearer, { paths: ["/x"] });
            expect(response.status, String(label)).toBe(401);
            expect(response.headers.get("WWW-Authenticate"), String(label)).toBe("Bearer");
        }
        expect(await rows("SELECT * FROM configs")).toEqual([]);
    });

    test("test_token_issued_for_this_service", async () => {
        const otherAudience = await token("https://cache.cocreiamo.com");
        expect(await (await configure(otherAudience, {})).json()).toMatchObject({ error: "unauthorized", claim: "aud" });
        const otherIssuer = await sign({}, { issuer: "https://issuer.example" });
        expect(await (await configure(otherIssuer, {})).json()).toMatchObject({ error: "unauthorized", claim: "iss" });
        expect(ISSUER).toBe("https://token.actions.githubusercontent.com");
        expect(env.AUDIENCE).toBe("https://status.cocreiamo.com");
    });

    test("test_only_site_repository_configures", async () => {
        await expectForbidden({ repository: undefined }, "repository");
        await expectForbidden({ repository_owner_id: "1" }, "repository_owner_id");
        await expectForbidden({ repository_owner_id: 220197847 }, "repository_owner_id");
        await expectForbidden({ repository: "cocreiamo/unknown-www" }, "repository");
        // A site of the list that is not watched is not configured.
        await expectForbidden({ repository: "cocreiamo/anima" }, "repository");
        // Every publication sends to one address: the token's repository chooses the site.
        expect((await configure(await sign({ repository: "cocreiamo/mellow-river-www" }), { name: "Other" })).status).toBe(204);
        expect(await rows("SELECT host, name FROM configs")).toEqual([{ host: "mellow-river.example", name: "Other" }]);
        // A repository the list gives to two watched sites configures neither.
        await seed({ "other.example": site(good.repository, true) });
        const response = await configure(await sign(), {});
        expect(response.status).toBe(403);
        expect(await response.json()).toEqual({ error: "forbidden", condition: "repository" });
        // The address must be the status page of a watched site.
        const elsewhere = new Request("https://status.roadmap.cocreiamo.com/config", {
            method: "POST",
            headers: { Authorization: `Bearer ${await sign()}` },
            body: "{}",
        });
        expect((await service().fetch(elsewhere, env)).status).toBe(404);
    });

    test("test_only_default_branch_configures", async () => {
        await expectForbidden({ ref: "refs/heads/feature" }, "ref");
        await expectForbidden({ ref: "refs/pull/1/merge" }, "ref");
        await expectForbidden({ ref_type: "tag" }, "ref_type");
        for (const event of ["pull_request", "pull_request_target", "schedule", "workflow_run", "issue_comment"])
            await expectForbidden({ event_name: event }, "event_name");
        expect((await configure(await sign({ event_name: "workflow_dispatch" }), {})).status).toBe(204);
    });

    test("test_only_shared_site_workflow_configures", async () => {
        await expectForbidden({ job_workflow_ref: good.workflow_ref }, "job_workflow_ref");
        await expectForbidden({ job_workflow_ref: "cocreiamo/.github/.github/workflows/check.yml@abc" }, "job_workflow_ref");
        await expectForbidden({ job_workflow_ref: "stranger/.github/.github/workflows/site.yml@abc" }, "job_workflow_ref");
        await expectForbidden({ job_workflow_ref: undefined }, "job_workflow_ref");
    });

    test("test_only_hosted_runner_configures", async () => {
        await expectForbidden({ runner_environment: "self-hosted" }, "runner_environment");
        await expectForbidden({ runner_environment: undefined }, "runner_environment");
    });

    test("test_configuration_checked", async () => {
        const bearer = await sign();
        for (const body of [
            "not json",
            [],
            "null",
            { other: 1 },
            { name: "" },
            { name: "x".repeat(81) },
            { name: 3 },
            { paths: [] },
            { paths: "/" },
            { paths: ["no-slash"] },
            { paths: ["/with space"] },
            { paths: ["/" + "x".repeat(200)] },
            { paths: Array.from({ length: 21 }, (_, i) => `/${i}`) },
            { paths: ["/", "/"] },
            { paths: ["//elsewhere.example/"] },
            { expect: 99 },
            { expect: 600 },
            { expect: 200.5 },
            { expect: "200" },
        ]) {
            const response = await configure(bearer, body);
            const label = JSON.stringify(body);
            expect(response.status, label).toBe(400);
            expect(await response.json(), label).toMatchObject({ error: "bad_request", reason: expect.any(String) });
        }
        expect(await rows("SELECT * FROM configs")).toEqual([]);
        expect((await service().fetch(new Request(`${PAGE}config`), env)).status).toBe(405);
    });

    test("test_configuration_stored", async () => {
        const response = await configure(await sign(), { name: " Cocreiamo ", paths: ["/", "/contact/"], expect: 200 });
        expect(response.status).toBe(204);
        expect(await rows("SELECT host, name, paths, expect FROM configs")).toEqual([
            { host: SITE, name: "Cocreiamo", paths: '["/","/contact/"]', expect: 200 },
        ]);
        expect((await configure(await sign(), {})).status).toBe(204);
        expect(await rows("SELECT name, paths, expect FROM configs")).toEqual([{ name: null, paths: '["/"]', expect: 200 }]);
        const { sent, queue } = fakeQueue();
        await configure(await sign(), { paths: ["/a/"], expect: 301 });
        await schedule({ ...env, CHECKS: queue }, 1);
        expect(sent[0].body.checks[0]).toEqual({ host: SITE, path: "/a/", expect: 301 });
    });
});
