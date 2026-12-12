import { CURRENT, folderOf, parsePointer, previewName, previewPrefix, publishedAt } from "./layout.ts";
import { serve } from "./serve.ts";
import type { Env, Pointer } from "./types.ts";

// How long one instance of the Worker trusts the pointer it read: a
// publication or a rollback is seen everywhere within this time.
const POINTER_TTL_MS = 10_000;
const pointers = new Map<string, { at: number; pointer: Pointer | null }>();

async function live(bucket: R2Bucket, name: string, now: number, ttl: number, prefix = ""): Promise<Pointer | null> {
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

// An entry of the list: the name of a live site, or a preview host whose
// previews are kept a number of days (ADR 0002). Anything else is no entry.
type Entry = { kind: "live"; binding: string } | { kind: "preview"; binding: string; days: number };

function entryOf(value: unknown): Entry | null {
    if (typeof value !== "object" || value === null) return null;
    const { binding, preview: marked, days } = value as { binding?: unknown; preview?: unknown; days?: unknown };
    if (typeof binding !== "string" || binding === "") return null;
    if (marked === undefined) return { kind: "live", binding };
    if (marked === true && typeof days === "number" && Number.isInteger(days) && days > 0) return { kind: "preview", binding, days };
    return null;
}

async function lookUp(env: Env, hostname: string): Promise<{ found: boolean; entry: Entry | null }> {
    const value: unknown = await env.SITES?.get(hostname, { type: "json", cacheTtl: SITE_TTL_S });
    return { found: value !== null && value !== undefined, entry: entryOf(value) };
}

function plain(status: number, text: string): Response {
    return new Response(`${text}\n`, { status, headers: { "Content-Type": "text/plain; charset=utf-8", "Cache-Control": "no-store" } });
}

function unindexed(response: Response): Response {
    const out = new Response(response.body, response);
    out.headers.set("X-Robots-Tag", "noindex, nofollow");
    return out;
}

const DAY_MS = 86_400_000;

// pr-<number>.<preview host>: served only when the preview host has an entry
// marked as such, from the bucket it names, under pr-<number>/; never indexed,
// and refused once older than the days of the entry or when its age cannot be told.
async function preview(request: Request, env: Env, hostname: string): Promise<Response | null> {
    const name = previewName(hostname);
    if (!name) return null;
    const { entry } = await lookUp(env, name.host);
    const bucket = (entry?.kind === "preview" ? env[entry.binding] : undefined) as R2Bucket | undefined;
    if (entry?.kind !== "preview" || !bucket) return null;
    const prefix = previewPrefix(name.number);
    const now = Date.now();
    const pointer = await live(bucket, entry.binding, now, env.POINTER_TTL_MS ?? POINTER_TTL_MS, prefix);
    if (!pointer) return unindexed(plain(404, "There is no preview of this pull request"));
    const at = publishedAt(pointer.version);
    if (at === null || now - at >= entry.days * DAY_MS) return unindexed(plain(410, "This preview has expired"));
    return unindexed(await serve(request, { bucket, folder: `${prefix}${folderOf(pointer.version)}`, headers: pointer.headers }));
}

export default {
    // env.SITES is the one list of the sites, written by
    // infrastructure/ (unit sites): a hostname to its entry, which
    // names the binding of its bucket.
    async fetch(request: Request, env: Env): Promise<Response> {
        const hostname = new URL(request.url).hostname;
        const { found, entry } = await lookUp(env, hostname);
        // A preview is looked up only for a name the list does not hold, so a live name costs what it cost.
        if (!found) return (await preview(request, env, hostname)) ?? plain(404, "No site answers at this name");
        const bucket = (entry?.kind === "live" ? env[entry.binding] : undefined) as R2Bucket | undefined;
        if (entry?.kind !== "live" || !bucket) return plain(404, "No site answers at this name");
        const pointer = await live(bucket, entry.binding, Date.now(), env.POINTER_TTL_MS ?? POINTER_TTL_MS);
        if (!pointer) return plain(503, "This site is not published yet");
        return serve(request, { bucket, folder: folderOf(pointer.version), headers: pointer.headers, links: pointer.links });
    },
};
