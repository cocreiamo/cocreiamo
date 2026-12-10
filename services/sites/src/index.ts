import { CURRENT, folderOf, parsePointer } from "./layout.ts";
import { serve } from "./serve.ts";
import type { Env, Pointer } from "./types.ts";

// How long one instance of the Worker trusts the pointer it read: a
// publication or a rollback is seen everywhere within this time.
const POINTER_TTL_MS = 10_000;
const pointers = new Map<string, { at: number; pointer: Pointer | null }>();

async function live(bucket: R2Bucket, name: string, now: number, ttl: number): Promise<Pointer | null> {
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

async function bindingOf(env: Env, hostname: string): Promise<string | undefined> {
    const site = await env.SITES?.get(hostname, { type: "json", cacheTtl: SITE_TTL_S });
    return (site as { binding?: string } | null)?.binding;
}

function plain(status: number, text: string): Response {
    return new Response(`${text}\n`, { status, headers: { "Content-Type": "text/plain; charset=utf-8", "Cache-Control": "no-store" } });
}

export default {
    // env.SITES is the one list of the sites, written by
    // infrastructure/ (unit sites): a hostname to its entry, which
    // names the binding of its bucket.
    async fetch(request: Request, env: Env): Promise<Response> {
        const binding = await bindingOf(env, new URL(request.url).hostname);
        const bucket = (binding ? env[binding] : undefined) as R2Bucket | undefined;
        if (!binding || !bucket) return plain(404, "No site answers at this name");
        const pointer = await live(bucket, binding, Date.now(), env.POINTER_TTL_MS ?? POINTER_TTL_MS);
        if (!pointer) return plain(503, "This site is not published yet");
        return serve(request, { bucket, folder: folderOf(pointer.version), headers: pointer.headers, links: pointer.links });
    },
};
