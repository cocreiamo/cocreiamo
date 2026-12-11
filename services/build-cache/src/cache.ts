// The Bazel HTTP cache protocol (ADR 0002): GET and HEAD read an entry, PUT writes it through the
// binding of the bucket, so no credential of the bucket leaves the Worker.
import type { JWTPayload } from "jose";

import { answer } from "./answer.ts";

export type Store = "ac" | "cas";

async function sha256(body: ArrayBuffer): Promise<string> {
    const digest = new Uint8Array(await crypto.subtle.digest("SHA-256", body));
    return [...digest].map((byte) => byte.toString(16).padStart(2, "0")).join("");
}

/**
 * The answer to a request for the entry `hash` of `store`. `writer` verifies
 * the job that sent the request and is asked only for a write.
 */
export async function cacheEntry(
    request: Request,
    env: Env,
    store: Store,
    hash: string,
    writer: () => Promise<JWTPayload | Response>,
): Promise<Response> {
    const key = `${store}/${hash}`;
    if (request.method === "GET") {
        const object = await env.CACHE.get(key);
        if (!object) return new Response(null, { status: 404, headers: { "Cache-Control": "no-store" } });
        return new Response(object.body, {
            status: 200,
            headers: { "Content-Length": String(object.size), "Content-Type": "application/octet-stream" },
        });
    }
    if (request.method === "HEAD") {
        const object = await env.CACHE.head(key);
        if (!object) return new Response(null, { status: 404, headers: { "Cache-Control": "no-store" } });
        return new Response(null, {
            status: 200,
            headers: { "Content-Length": String(object.size), "Content-Type": "application/octet-stream" },
        });
    }
    if (request.method !== "PUT") return answer(405, { error: "method_not_allowed" }, { Allow: "GET, HEAD, PUT" });
    // Verified with no audience, a token asked for any other service would pass.
    if (!env.AUDIENCE) return answer(500, { error: "not_configured" });

    const verified = await writer();
    if (verified instanceof Response) return verified;
    const body = await request.arrayBuffer();
    // The content-addressed store is keyed by the digest of what it holds: an entry that does not match is never stored.
    if (store === "cas" && (await sha256(body)) !== hash) return answer(422, { error: "digest_mismatch" });
    await env.CACHE.put(key, body);
    return answer(200, { stored: key });
}
