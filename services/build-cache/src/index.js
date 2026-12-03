import { createRemoteJWKSet, errors, jwtVerify } from "jose";

import { temporaryCredentials } from "./credentials.js";
import { failedCondition } from "./writers.js";

const ISSUER = "https://token.actions.githubusercontent.com";

const SETTINGS = /** @type {const} */ (["AUDIENCE", "BUCKET", "R2_ACCOUNT_ID", "R2_PARENT_ACCESS_KEY_ID", "R2_PARENT_SECRET_ACCESS_KEY"]);

/** @param {number} status @param {object} body @param {Record<string, string>} [headers] */
function answer(status, body, headers) {
    return Response.json(body, { status, headers: { "Cache-Control": "no-store", ...headers } });
}

/** @param {string} reason @param {string} [claim] the claim at fault, when the fault is one claim */
function unauthorized(reason, claim) {
    return answer(401, { error: "unauthorized", reason, claim }, { "WWW-Authenticate": "Bearer" });
}

/**
 * The Worker, given where the keys that verify a token come from.
 *
 * @param {import("./types").Keys} keys
 */
export function worker(keys) {
    return {
        /** @param {Request} request @param {Env} env */
        async fetch(request, env) {
            if (new URL(request.url).pathname !== "/credentials") return answer(404, { error: "not_found" });
            if (request.method !== "POST") return answer(405, { error: "method_not_allowed" }, { Allow: "POST" });
            // Verified with no audience, a token asked for any other service would pass.
            if (SETTINGS.some((name) => !env[name])) return answer(500, { error: "not_configured" });

            const bearer = /^Bearer (\S+)$/.exec(request.headers.get("Authorization") ?? "");
            if (!bearer) return unauthorized("ERR_TOKEN_MISSING");
            let claims;
            try {
                const verified = await jwtVerify(bearer[1], keys, {
                    issuer: ISSUER,
                    audience: env.AUDIENCE,
                    algorithms: ["RS256"],
                    requiredClaims: ["exp"],
                });
                claims = verified.payload;
            } catch (error) {
                // Anything else is a fault of ours or of the network, and is not answered as a bad token.
                if (!(error instanceof errors.JOSEError)) throw error;
                return unauthorized(error.code, "claim" in error ? String(error.claim) : undefined);
            }

            const condition = failedCondition(claims);
            if (condition) return answer(403, { error: "forbidden", condition });
            return answer(200, await temporaryCredentials(env, Math.floor(Date.now() / 1000)));
        },
    };
}

export default worker(createRemoteJWKSet(new URL(`${ISSUER}/.well-known/jwks`)));
