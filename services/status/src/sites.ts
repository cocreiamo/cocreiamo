// The sites watched and how each is watched: the list is the platform's,
// written by its pipeline into a namespace of keys; the way of watching
// comes from the last publication of the site, and a site that never said
// anything is watched by default.

import type { Site, Watch } from "./types.d.ts";

export const DEFAULT_PATHS = ["/"];
export const DEFAULT_EXPECT = 200;

const MAX_NAME = 80;
const MAX_PATHS = 20;
const MAX_PATH = 200;
const KEYS = ["name", "paths", "expect"];

/** A row of the table `configs`, as the queries read it. */
export interface ConfigRow {
    name: string | null;
    paths: string;
    expect: number;
}

const watched = (entry: unknown): entry is Site =>
    !!entry && typeof entry === "object" && (entry as Site).status === true && typeof (entry as Site).repository === "string";

/**
 * Every watched site of the list, by the name it answers at. The list is
 * read whole, a thousand names to a call, from the metadata of its keys:
 * no value is read one by one.
 */
export async function listSites(env: Env): Promise<Map<string, Site>> {
    const sites = new Map<string, Site>();
    let cursor: string | undefined;
    for (;;) {
        const page: KVNamespaceListResult<Site, string> = await env.SITES.list<Site>({ cursor });
        for (const key of page.keys) if (watched(key.metadata)) sites.set(key.name, key.metadata);
        if (page.list_complete) return sites;
        cursor = page.cursor;
    }
}

/**
 * The site a status page is asked for: the name it answers at, without the
 * leading `status.`; null when the list has no watched site there.
 */
export async function siteOfStatusHost(env: Env, hostname: string): Promise<string | null> {
    if (!hostname.startsWith("status.")) return null;
    const host = hostname.slice("status.".length);
    return watched(await env.SITES.get(host, "json")) ? host : null;
}

/**
 * The site whose repository a token names; null when no watched site of
 * the list names it. A repository configures one site: when the list gives
 * it several, none is chosen.
 */
export function siteOfRepository(sites: Map<string, Site>, repository: unknown): string | null {
    if (typeof repository !== "string") return null;
    const hosts = [...sites].filter(([, site]) => site.repository === repository).map(([host]) => host);
    return hosts.length === 1 ? (hosts[0] ?? null) : null;
}

/**
 * How a site is watched, from its stored configuration or by default.
 */
export function watchOf(host: string, row: ConfigRow | null | undefined): Watch {
    if (!row) return { host, name: host, paths: DEFAULT_PATHS, expect: DEFAULT_EXPECT };
    return { host, name: row.name ?? host, paths: JSON.parse(row.paths), expect: row.expect };
}

/**
 * The configuration a publication sends, checked: the first fault as a
 * plain sentence, or the configuration to store.
 */
export function checkedConfig(
    host: string,
    body: unknown,
): { fault: string } | { config: { name: string | null; paths: string[]; expect: number } } {
    if (!body || typeof body !== "object" || Array.isArray(body)) return { fault: "the body is not a JSON object" };
    const extra = Object.keys(body).filter((key) => !KEYS.includes(key));
    if (extra.length) return { fault: `unknown fields: ${extra.join(", ")}` };
    const { name, paths, expect } = body as Record<string, unknown>;

    if (name !== undefined && (typeof name !== "string" || !name.trim() || name.length > MAX_NAME))
        return { fault: `name must be a text of 1 to ${MAX_NAME} characters` };
    if (paths !== undefined) {
        if (!Array.isArray(paths) || paths.length === 0 || paths.length > MAX_PATHS)
            return { fault: `paths must be a list of 1 to ${MAX_PATHS} paths` };
        for (const path of paths) {
            if (typeof path !== "string" || path.length > MAX_PATH || !/^\/[\x21-\x7e]*$/.test(path))
                return { fault: `every path starts with "/", has no space and at most ${MAX_PATH} characters` };
            // A path that would make the address name another host is not a path of this site.
            if (new URL(path, `https://${host}`).host !== host) return { fault: `the path ${path} leaves the site` };
        }
        if (new Set(paths).size !== paths.length) return { fault: "paths must not repeat" };
    }
    if (expect !== undefined && (!Number.isInteger(expect) || (expect as number) < 100 || (expect as number) > 599))
        return { fault: "expect must be a status code between 100 and 599" };

    return {
        config: {
            name: typeof name === "string" ? name.trim() : null,
            paths: (paths as string[] | undefined) ?? DEFAULT_PATHS,
            expect: (expect as number | undefined) ?? DEFAULT_EXPECT,
        },
    };
}
