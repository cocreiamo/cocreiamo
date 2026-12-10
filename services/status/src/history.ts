// What the page shows, computed from the changes of state alone. The way a
// day's uptime is computed (the time down that falls within the day, over
// the time watched within it, for each of the last 90 days) follows the
// status page of UptimeFlare (github.com/lyc8503/UptimeFlare, Apache-2.0);
// the code is ours.

import { watchOf, type ConfigRow } from "./sites.ts";
import type { Event, Interval, Status } from "./types.d.ts";

export const DAYS = 90;
const DAY = 86_400;
const INCIDENTS_SHOWN = 20;
// Three intervals of the schedule: pageSaysWhenChecksStopped holds the threshold and its reason.
export const STALE_AFTER_SECONDS = 900;

/** A row of the table `state`, as the page reads it. */
interface StateRow {
    path: string;
    up: number;
    since: number;
}

const overlap = (x1: number, x2: number, y1: number, y2: number): number => Math.max(0, Math.min(x2, y2) - Math.max(x1, y1));

/**
 * The intervals an address was down, from its changes of state in time
 * order; one still open ends at null.
 */
export function downIntervals(events: Event[]): Interval[] {
    const intervals: Interval[] = [];
    for (const event of events) {
        const open = intervals.at(-1);
        if (!event.up && (!open || open.end !== null))
            intervals.push({ start: event.at, end: null, reason: event.reason, statusCode: event.status_code });
        if (event.up && open && open.end === null) open.end = event.at;
    }
    return intervals;
}

/**
 * The uptime of each of the last days, oldest first, in percent; null for
 * a day the address was not watched at all.
 *
 * `events` are in time order and `now` is in seconds.
 */
export function dailyUptime(events: Event[], now: number, days = DAYS): { day: string; percent: number | null; down: number }[] {
    if (!events.length)
        return Array.from({ length: days }, (_, i) => ({ day: dayName(startOfDay(now) - (days - 1 - i) * DAY), percent: null, down: 0 }));
    const watchedSince = events[0]?.at ?? now;
    const down = downIntervals(events);
    const today = startOfDay(now);
    return Array.from({ length: days }, (_, i) => {
        const start = today - (days - 1 - i) * DAY;
        const end = start + DAY;
        const watched = overlap(start, end, watchedSince, now);
        const downtime = down.reduce((sum, interval) => sum + overlap(start, end, interval.start, interval.end ?? now), 0);
        return { day: dayName(start), percent: watched > 0 ? ((watched - downtime) / watched) * 100 : null, down: downtime };
    });
}

const startOfDay = (seconds: number): number => seconds - (seconds % DAY);
const dayName = (seconds: number): string => new Date(seconds * 1000).toISOString().slice(0, 10);

/**
 * Everything the page of one site shows.
 * `now` is in seconds.
 */
export async function statusOf(env: Env, host: string, now: number): Promise<Status> {
    const since = startOfDay(now) - (DAYS - 1) * DAY;
    const results = await env.DB.batch<unknown>([
        env.DB.prepare("SELECT name, paths, expect FROM configs WHERE host = ?").bind(host),
        env.DB.prepare("SELECT path, up, since FROM state WHERE host = ?").bind(host),
        // The changes within the window, and for each address the last one
        // before it, which tells the state the window starts in.
        env.DB.prepare(
            `SELECT path, up, at, status_code, reason FROM events WHERE host = ?1 AND at >= ?2
             UNION ALL
             SELECT path, up, MAX(at) AS at, status_code, reason FROM events WHERE host = ?1 AND at < ?2 GROUP BY path
             ORDER BY at`,
        ).bind(host, since),
        env.DB.prepare("SELECT MAX(at) AS at FROM runs"),
    ]);
    // `batch` types every statement alike: the rows of each are typed by the query that made them.
    const [config, state, events, run] = results as [
        D1Result<ConfigRow>,
        D1Result<StateRow>,
        D1Result<Event>,
        D1Result<{ at: number | null }>,
    ];
    const watch = watchOf(host, config.results[0]);
    const states = new Map(state.results.map((row) => [row.path, row]));
    const all = events.results;

    const paths = watch.paths.map((path) => {
        const own = all.filter((event) => event.path === path);
        const current = states.get(path);
        return {
            path,
            up: current ? current.up === 1 : null,
            since: current ? current.since : null,
            days: dailyUptime(own, now),
            incidents: downIntervals(own),
        };
    });
    const incidents = paths
        .flatMap(({ path, incidents: own }) => own.map((incident) => ({ path, ...incident })))
        .filter((incident) => (incident.end ?? now) >= since)
        // A list made here: sorting it in place changes nothing else (the lib is ES2022, which has no toSorted).
        // oxlint-disable-next-line unicorn/no-array-sort
        .sort((a, b) => b.start - a.start)
        .slice(0, INCIDENTS_SHOWN);
    const lastRun = run.results[0]?.at ?? null;
    const stale = lastRun === null || now - lastRun > STALE_AFTER_SECONDS;
    // What was last seen is not what is: with no recent run no address is said to be up or down.
    const shown = stale ? paths.map((entry) => ({ ...entry, up: null, since: null })) : paths;
    const known = shown.filter((entry) => entry.up !== null);
    const overall = stale
        ? paths.some((entry) => entry.up !== null)
            ? "stale"
            : "unknown"
        : known.length === 0
          ? "unknown"
          : known.every((entry) => entry.up)
            ? "up"
            : known.some((entry) => entry.up)
              ? "partial"
              : "down";
    return {
        host,
        name: watch.name,
        overall,
        checkedAt: lastRun,
        paths: shown.map(({ path, up, since: from, days }) => ({ path, up, since: from, days })),
        incidents,
    };
}
