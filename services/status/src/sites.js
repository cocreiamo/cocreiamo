// The sites watched and how each is watched: the list is the platform's,
// written by its pipeline into a namespace of keys; the way of watching
// comes from the last publication of the site, and a site that never said
// anything is watched by default.

export const DEFAULT_PATHS = ["/"];
export const DEFAULT_EXPECT = 200;

const MAX_NAME = 80;
const MAX_PATHS = 20;
const MAX_PATH = 200;
const KEYS = ["name", "paths", "expect"];

/** @typedef {import("./types").Site} Site */
/** @typedef {import("./types").Watch} Watch */

/** @param {unknown} entry @returns {entry is Site} */
const watched = (entry) =>
    !!entry &&
    typeof entry === "object" &&
    /** @type {Site} */ (entry).status === true &&
    typeof (/** @type {Site} */ (entry).repository) === "string";

/**
 * Every watched site of the list, by the name it answers at. The list is
 * read whole, a thousand names to a call, from the metadata of its keys:
 * no value is read one by one.
 *
 * @param {Env} env
 * @returns {Promise<Map<string, Site>>}
 */
export async function listSites(env) {
    /** @type {Map<string, Site>} */
    const sites = new Map();
    /** @type {string | undefined} */
    let cursor;
    for (;;) {
        /** @type {KVNamespaceListResult<Site, string>} */
        const page = await env.SITES.list({ cursor });
        for (const key of page.keys) if (watched(key.metadata)) sites.set(key.name, key.metadata);
        if (page.list_complete) return sites;
        cursor = page.cursor;
    }
}

/**
 * The site a status page is asked for: the name it answers at, without the
 * leading `status.`; null when the list has no watched site there.
 *
 * @param {Env} env @param {string} hostname
 */
export async function siteOfStatusHost(env, hostname) {
    if (!hostname.startsWith("status.")) return null;
    const host = hostname.slice("status.".length);
    return watched(await env.SITES.get(host, "json")) ? host : null;
}

/**
 * The site whose repository a token names; null when no watched site of
 * the list names it. A repository configures one site: when the list gives
 * it several, none is chosen.
 *
 * @param {Map<string, Site>} sites @param {unknown} repository
 */
export function siteOfRepository(sites, repository) {
    if (typeof repository !== "string") return null;
    const hosts = [...sites].filter(([, site]) => site.repository === repository).map(([host]) => host);
    return hosts.length === 1 ? hosts[0] : null;
}

/**
 * How a site is watched, from its stored configuration or by default.
 *
 * @param {string} host
 * @param {{ name: string | null, paths: string, expect: number } | null | undefined} row
 * @returns {Watch}
 */
export function watchOf(host, row) {
    if (!row) return { host, name: host, paths: DEFAULT_PATHS, expect: DEFAULT_EXPECT };
    return { host, name: row.name ?? host, paths: JSON.parse(row.paths), expect: row.expect };
}

/**
 * The configuration a publication sends, checked: the first fault as a
 * plain sentence, or the configuration to store.
 *
 * @param {string} host
 * @param {unknown} body
 * @returns {{ fault: string } | { config: { name: string | null, paths: string[], expect: number } }}
 */
export function checkedConfig(host, body) {
    if (!body || typeof body !== "object" || Array.isArray(body)) return { fault: "the body is not a JSON object" };
    const extra = Object.keys(body).filter((key) => !KEYS.includes(key));
    if (extra.length) return { fault: `unknown fields: ${extra.join(", ")}` };
    const { name, paths, expect } = /** @type {Record<string, unknown>} */ (body);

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
    if (expect !== undefined && (!Number.isInteger(expect) || /** @type {number} */ (expect) < 100 || /** @type {number} */ (expect) > 599))
        return { fault: "expect must be a status code between 100 and 599" };

    return {
        config: {
            name: typeof name === "string" ? name.trim() : null,
            paths: /** @type {string[] | undefined} */ (paths) ?? DEFAULT_PATHS,
            expect: /** @type {number | undefined} */ (expect) ?? DEFAULT_EXPECT,
        },
    };
}
