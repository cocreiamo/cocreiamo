// The schedule and the checks. The schedule puts every address to check on
// the queue, a hundred to a message; each message is checked by the
// consumer, which writes only when an address changes state. One row per
// check is never written: the rows grow with incidents, not with time.

import { listSites, watchOf, type ConfigRow } from "./sites.ts";
import type { Check, Result } from "./types.d.ts";

export const CHECKS_PER_MESSAGE = 100;
// The most messages the queue takes in one call.
const MESSAGES_PER_SEND = 100;
export const TIMEOUT_MS = 10_000;
const PARALLEL = 6;
export const USER_AGENT = "status-monitor (+https://github.com/cocreiamo/status)";
// The runs of the schedule older than this are forgotten: the page shows the last one.
const RUNS_KEPT_SECONDS = 86_400;

/**
 * Every address of every site, as the checks to make.
 */
export async function checksOf(env: Env): Promise<Check[]> {
    const { results } = await env.DB.prepare("SELECT host, name, paths, expect FROM configs").all<ConfigRow & { host: string }>();
    const rows = new Map(results.map((row) => [row.host, row]));
    const sites = await listSites(env);
    return [...sites.keys()].flatMap((host) => {
        const watch = watchOf(host, rows.get(host));
        return watch.paths.map((path) => ({ host, path, expect: watch.expect }));
    });
}

/**
 * The run of the schedule: every check on the queue, and the time of the run.
 * `now` is in seconds.
 */
export async function schedule(env: Env, now: number): Promise<{ checks: number; messages: number }> {
    const checks = await checksOf(env);
    const messages: MessageSendRequest<{ checks: Check[] }>[] = [];
    for (let at = 0; at < checks.length; at += CHECKS_PER_MESSAGE)
        messages.push({ body: { checks: checks.slice(at, at + CHECKS_PER_MESSAGE) } });
    for (let at = 0; at < messages.length; at += MESSAGES_PER_SEND) await env.CHECKS.sendBatch(messages.slice(at, at + MESSAGES_PER_SEND));
    await env.DB.batch([
        env.DB.prepare("INSERT INTO runs (at) VALUES (?)").bind(now),
        env.DB.prepare("DELETE FROM runs WHERE at < ?").bind(now - RUNS_KEPT_SECONDS),
    ]);
    return { checks: checks.length, messages: messages.length };
}

// The only address the heartbeat is told at: the monitoring service's.
const HEARTBEAT = /^https:\/\/hc-ping\.com\/[0-9a-f-]+$/;

/**
 * Tells the heartbeat that a run of the schedule has ended. It never fails
 * the run: a heartbeat that cannot be reached is a silence the service
 * itself reports.
 */
export async function tellHeartbeat(env: Env, fetcher: typeof fetch): Promise<void> {
    const url = env.HEARTBEAT_URL;
    if (!url || !HEARTBEAT.test(url)) {
        console.error(JSON.stringify({ event: "heartbeat_not_told", reason: url ? "address_not_the_services" : "no_address" }));
        return;
    }
    try {
        const response = await fetcher(url, { method: "GET", signal: AbortSignal.timeout(TIMEOUT_MS) });
        await response.body?.cancel();
        if (!response.ok) console.error(JSON.stringify({ event: "heartbeat_not_told", reason: `status_${response.status}` }));
    } catch {
        console.error(JSON.stringify({ event: "heartbeat_not_told", reason: "unreachable" }));
    }
}

/**
 * One check: the address answers with the status it is expected to.
 */
export async function check(address: Check, fetcher: typeof fetch): Promise<Result> {
    try {
        const response = await fetcher(new URL(address.path, `https://${address.host}`), {
            method: "GET",
            redirect: "follow",
            headers: { "User-Agent": USER_AGENT },
            signal: AbortSignal.timeout(TIMEOUT_MS),
        });
        // The body is not read: only whether the site answers as expected.
        await response.body?.cancel();
        const up = response.status === address.expect;
        return { up, statusCode: response.status, reason: up ? null : `status ${response.status}, expected ${address.expect}` };
    } catch (error) {
        const name = error instanceof Error ? error.name : "";
        return {
            up: false,
            statusCode: null,
            reason: name === "TimeoutError" ? `no answer within ${TIMEOUT_MS / 1000} s` : "the address could not be reached",
        };
    }
}

/**
 * Writes a result only when it changes the state of the address, or the
 * address was never seen; returns whether it wrote. `now` is in seconds.
 */
export async function record(env: Env, each: Check, result: Result, now: number): Promise<boolean> {
    const known = await env.DB.prepare("SELECT up FROM state WHERE host = ? AND path = ?")
        .bind(each.host, each.path)
        .first<{ up: number }>();
    const up = result.up ? 1 : 0;
    if (known && known.up === up) return false;
    await env.DB.batch([
        env.DB.prepare(
            "INSERT INTO state (host, path, up, since) VALUES (?1, ?2, ?3, ?4) ON CONFLICT (host, path) DO UPDATE SET up = ?3, since = ?4",
        ).bind(each.host, each.path, up, now),
        env.DB.prepare("INSERT INTO events (host, path, up, at, status_code, reason) VALUES (?, ?, ?, ?, ?, ?)").bind(
            each.host,
            each.path,
            up,
            now,
            result.statusCode,
            result.reason,
        ),
    ]);
    return true;
}

/**
 * The consumer: every check of every message. A site that does not answer
 * is a result; only a fault of ours (the database) sends the message back
 * to the queue.
 */
export async function consume(batch: MessageBatch<{ checks: Check[] }>, env: Env, fetcher: typeof fetch): Promise<void> {
    for (const message of batch.messages) {
        const checks = message.body.checks;
        const results = Array.from<Result>({ length: checks.length });
        let next = 0;
        // A Worker keeps at most six connections open at once: six checks at a time.
        const lane = async () => {
            while (next < checks.length) {
                const at = next++;
                results[at] = await check(checks[at] as Check, fetcher);
            }
        };
        await Promise.all(Array.from({ length: Math.min(PARALLEL, checks.length) }, lane));
        try {
            const now = Math.floor(Date.now() / 1000);
            for (const [at, each] of checks.entries()) await record(env, each, results[at] as Result, now);
            message.ack();
        } catch {
            message.retry();
        }
    }
}
