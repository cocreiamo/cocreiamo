import { createRemoteJWKSet, errors, jwtVerify, type JWTPayload } from "jose";

import { failedCondition } from "./claims.ts";
import { statusOf } from "./history.ts";
import { consume, schedule, tellHeartbeat } from "./monitor.ts";
import { render, STYLE } from "./page.ts";
import type { Check, Keys, Site } from "./types.d.ts";
import { checkedConfig, listSites, siteOfRepository, siteOfStatusHost } from "./sites.ts";

const ISSUER = "https://token.actions.githubusercontent.com";

// Nothing is loaded from elsewhere, nothing runs, nothing frames the page.
const CSP = "default-src 'none'; style-src 'self'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'";
const PAGE_HEADERS = {
    "Content-Security-Policy": CSP,
    "X-Content-Type-Options": "nosniff",
    "Referrer-Policy": "no-referrer",
    // A minute: the state changes at most every five.
    "Cache-Control": "public, max-age=60",
};

function answer(status: number, body: object, headers?: Record<string, string>): Response {
    return Response.json(body, { status, headers: { "Cache-Control": "no-store", ...headers } });
}

function unauthorized(reason: string, claim?: string): Response {
    return answer(401, { error: "unauthorized", reason, claim }, { "WWW-Authenticate": "Bearer" });
}

/**
 * The configuration of a site, sent by its publication. The shared
 * workflow does not know the name of the site, so it sends to one address:
 * the site is the one whose repository the token names.
 */
async function configure(request: Request, env: Env, sites: Map<string, Site>, keys: Keys): Promise<Response> {
    if (request.method !== "POST") return answer(405, { error: "method_not_allowed" }, { Allow: "POST" });
    if (!env.AUDIENCE) return answer(500, { error: "not_configured" });
    const bearer = /^Bearer (\S+)$/.exec(request.headers.get("Authorization") ?? "");
    if (!bearer) return unauthorized("ERR_TOKEN_MISSING");
    let claims: JWTPayload;
    try {
        const verified = await jwtVerify(bearer[1] as string, keys, {
            issuer: ISSUER,
            audience: env.AUDIENCE,
            algorithms: ["RS256"],
            requiredClaims: ["exp"],
        });
        claims = verified.payload;
    } catch (error) {
        if (!(error instanceof errors.JOSEError)) throw error;
        return unauthorized(error.code, "claim" in error ? String(error.claim) : undefined);
    }
    const host = siteOfRepository(sites, claims.repository);
    if (!host) return answer(403, { error: "forbidden", condition: "repository" });
    const condition = failedCondition(claims, sites.get(host) as Site);
    if (condition) return answer(403, { error: "forbidden", condition });

    let body: unknown;
    try {
        body = await request.json();
    } catch {
        return answer(400, { error: "bad_request", reason: "the body is not JSON" });
    }
    const checked = checkedConfig(host, body);
    if ("fault" in checked) return answer(400, { error: "bad_request", reason: checked.fault });
    const { name, paths, expect } = checked.config;
    await env.DB.prepare(
        "INSERT INTO configs (host, name, paths, expect, updated_at) VALUES (?1, ?2, ?3, ?4, ?5) ON CONFLICT (host) DO UPDATE SET name = ?2, paths = ?3, expect = ?4, updated_at = ?5",
    )
        .bind(host, name, JSON.stringify(paths), expect, Math.floor(Date.now() / 1000))
        .run();
    return new Response(null, { status: 204, headers: { "Cache-Control": "no-store" } });
}

/**
 * The Worker, given where the keys that verify a token come from and how it
 * reaches a site.
 */
export function worker(keys: Keys, fetcher: typeof fetch = (input, init) => fetch(input, init)) {
    return {
        async fetch(request: Request, env: Env) {
            const url = new URL(request.url);
            // The list is read once: whole for a configuration, one name for a page.
            if (url.pathname === "/config") {
                const sites = await listSites(env);
                if (!url.hostname.startsWith("status.") || !sites.has(url.hostname.slice("status.".length)))
                    return answer(404, { error: "not_found" });
                return configure(request, env, sites, keys);
            }
            const host = await siteOfStatusHost(env, url.hostname);
            if (!host) return answer(404, { error: "not_found" });
            if (request.method !== "GET" && request.method !== "HEAD")
                return answer(405, { error: "method_not_allowed" }, { Allow: "GET, HEAD" });
            if (url.pathname === "/style.css")
                return new Response(STYLE, { headers: { ...PAGE_HEADERS, "Content-Type": "text/css; charset=utf-8" } });
            if (url.pathname === "/status.json")
                return Response.json(await statusOf(env, host, Math.floor(Date.now() / 1000)), {
                    headers: { ...PAGE_HEADERS, "Access-Control-Allow-Origin": "*" },
                });
            if (url.pathname === "/")
                return new Response(render(await statusOf(env, host, Math.floor(Date.now() / 1000))), {
                    headers: { ...PAGE_HEADERS, "Content-Type": "text/html; charset=utf-8" },
                });
            return answer(404, { error: "not_found" });
        },

        async scheduled(controller, env) {
            await schedule(env, Math.floor(controller.scheduledTime / 1000));
            await tellHeartbeat(env, fetcher);
        },

        async queue(batch, env) {
            await consume(batch, env, fetcher);
        },
    } satisfies ExportedHandler<Env, { checks: Check[] }>;
}

export default worker(createRemoteJWKSet(new URL(`${ISSUER}/.well-known/jwks`)));
