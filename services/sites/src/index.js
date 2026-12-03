import { CURRENT, folderOf, parsePointer } from "./layout.js";
import { serve } from "./serve.js";

// How long one instance of the Worker trusts the pointer it read: a
// publication or a rollback is seen everywhere within this time.
const POINTER_TTL_MS = 10_000;
/** @type {Map<string, { at: number, pointer: import("./types").Pointer | null }>} */
const pointers = new Map();

/** @param {R2Bucket} bucket @param {string} name @param {number} now @param {number} ttl */
async function live(bucket, name, now, ttl) {
    const known = pointers.get(name);
    if (known && now - known.at < ttl) return known.pointer;
    const object = await bucket.get(CURRENT);
    const pointer = object ? parsePointer(await object.text()) : null;
    pointers.set(name, { at: now, pointer });
    return pointer;
}

// How long the edge keeps a site's entry of the list it read (the least KV
// allows): a new site answers within this time.
const SITE_TTL_S = 60;

/** @param {import("./types").Env} env @param {string} hostname */
async function bindingOf(env, hostname) {
    const site = await env.SITES?.get(hostname, { type: "json", cacheTtl: SITE_TTL_S });
    return /** @type {{ binding?: string } | null} */ (site)?.binding;
}

/** @param {number} status @param {string} text */
function plain(status, text) {
    return new Response(`${text}\n`, { status, headers: { "Content-Type": "text/plain; charset=utf-8", "Cache-Control": "no-store" } });
}

export default {
    // env.SITES is the one list of the sites, written by
    // cocreiamo/infrastructure (unit sites): a hostname to its entry, which
    // names the binding of its bucket.
    /** @param {Request} request @param {import("./types").Env} env */
    async fetch(request, env) {
        const binding = await bindingOf(env, new URL(request.url).hostname);
        const bucket = /** @type {R2Bucket | undefined} */ (binding ? env[binding] : undefined);
        if (!binding || !bucket) return plain(404, "No site answers at this name");
        const pointer = await live(bucket, binding, Date.now(), env.POINTER_TTL_MS ?? POINTER_TTL_MS);
        if (!pointer) return plain(503, "This site is not published yet");
        return serve(request, { bucket, folder: folderOf(pointer.version), headers: pointer.headers });
    },
};
