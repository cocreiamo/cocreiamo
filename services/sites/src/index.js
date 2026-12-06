import { CURRENT, folderOf, parsePointer, previewName, previewPrefix, publishedAt } from "./layout.js";
import { serve } from "./serve.js";

// How long one instance of the Worker trusts the pointer it read: a
// publication or a rollback is seen everywhere within this time.
const POINTER_TTL_MS = 10_000;
/** @type {Map<string, { at: number, pointer: import("./types").Pointer | null }>} */
const pointers = new Map();

/** @param {R2Bucket} bucket @param {string} name @param {number} now @param {number} ttl @param {string} [prefix] */
async function live(bucket, name, now, ttl, prefix = "") {
    const known = pointers.get(name + prefix);
    if (known && now - known.at < ttl) return known.pointer;
    const object = await bucket.get(prefix + CURRENT);
    const pointer = object ? parsePointer(await object.text()) : null;
    pointers.set(name + prefix, { at: now, pointer });
    return pointer;
}

// How long the edge keeps a site's entry of the list it read (the least KV
// allows): a new site answers within this time.
const SITE_TTL_S = 60;

/** @param {import("./types").Env} env @param {string} hostname */
async function entryOf(env, hostname) {
    const site = await env.SITES?.get(hostname, { type: "json", cacheTtl: SITE_TTL_S });
    return /** @type {{ binding?: string, preview?: boolean } | null} */ (site);
}

// A preview is kept this long: the lifecycle of its bucket removes it, and the
// Worker stops serving it at the same age, whatever the lifecycle did.
const PREVIEW_MAX_AGE_MS = 14 * 86_400_000;

/** @param {Response} response */
function unindexed(response) {
    const out = new Response(response.body, response);
    out.headers.set("X-Robots-Tag", "noindex, nofollow");
    return out;
}

// pr-<number>.<preview host>: the entry of <preview host> in the list of the
// sites has preview true and names the preview bucket of one site. A name of a
// live site never answers here, and the entry of a preview host never answers
// without a pull request in front of its name.
/** @param {Request} request @param {import("./types").Env} env @param {{ number: string, host: string }} name */
async function preview(request, env, { number, host }) {
    const entry = await entryOf(env, host);
    const bucket = /** @type {R2Bucket | undefined} */ (entry?.preview === true && entry.binding ? env[entry.binding] : undefined);
    if (!entry?.binding || !bucket) return null;
    const prefix = previewPrefix(number);
    const now = Date.now();
    const pointer = await live(bucket, entry.binding, now, env.POINTER_TTL_MS ?? POINTER_TTL_MS, prefix);
    if (!pointer) return unindexed(plain(404, "There is no preview of this pull request"));
    const at = publishedAt(pointer.version);
    if (at === null || now - at >= PREVIEW_MAX_AGE_MS) return unindexed(plain(410, "This preview has expired"));
    return unindexed(await serve(request, { bucket, folder: `${prefix}${folderOf(pointer.version)}`, headers: pointer.headers }));
}

/** @param {number} status @param {string} text */
function plain(status, text) {
    return new Response(`${text}\n`, { status, headers: { "Content-Type": "text/plain; charset=utf-8", "Cache-Control": "no-store" } });
}

export default {
    // env.SITES is the one list of the sites, written by
    // infrastructure/ (unit sites): a hostname to its entry, which
    // names the binding of its bucket.
    /** @param {Request} request @param {import("./types").Env} env */
    async fetch(request, env) {
        const hostname = new URL(request.url).hostname;
        const entry = await entryOf(env, hostname);
        if (!entry) {
            const name = previewName(hostname);
            const answer = name && (await preview(request, env, name));
            return answer || plain(404, "No site answers at this name");
        }
        const binding = entry.preview === true ? undefined : entry.binding;
        const bucket = /** @type {R2Bucket | undefined} */ (binding ? env[binding] : undefined);
        if (!binding || !bucket) return plain(404, "No site answers at this name");
        const pointer = await live(bucket, binding, Date.now(), env.POINTER_TTL_MS ?? POINTER_TTL_MS);
        if (!pointer) return plain(503, "This site is not published yet");
        return serve(request, { bucket, folder: folderOf(pointer.version), headers: pointer.headers });
    },
};
