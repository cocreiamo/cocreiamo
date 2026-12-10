import { SignJWT } from "jose";

import type { Answer } from "./types.ts";

// Longer than the build of a job, so a write at its end still succeeds;
// shorter than a day, so credentials read from a log soon open nothing.
export const TTL_SECONDS = 3600;

// What the build tool does to read and to write a file, in one request or
// in parts. Listing, deleting and copying are left out: a writer cannot
// learn what the bucket holds, nor remove it (ADR 0001).
export const ACTIONS = Object.freeze([
    "GetObject",
    "HeadObject",
    "PutObject",
    "CreateMultipartUpload",
    "UploadPart",
    "CompleteMultipartUpload",
    "AbortMultipartUpload",
]);

// The folders of the bucket: the records of actions, the files, the mirror.
export const PREFIXES = Object.freeze(["ac/", "cas/", "mirror/"]);

/**
 * Credentials of the storage derived from the parent token without asking
 * the storage, as it documents under "Locally (client-side signing)":
 * https://developers.cloudflare.com/r2/api/s3/temporary-credentials/
 *
 * `now` is in seconds since the epoch.
 */
export async function temporaryCredentials(env: Env, now: number): Promise<Answer> {
    const host = `${env.R2_ACCOUNT_ID}.r2.cloudflarestorage.com`;
    const expires = now + TTL_SECONDS;
    const jwt = await new SignJWT({ bucket: env.BUCKET, actions: ACTIONS, paths: { prefixPaths: PREFIXES, objectPaths: [] } })
        .setProtectedHeader({ alg: "HS256", typ: "JWT" })
        .setSubject(env.R2_ACCOUNT_ID)
        .setIssuer(env.R2_PARENT_ACCESS_KEY_ID)
        .setAudience(host)
        .setIssuedAt(now)
        .setExpirationTime(expires)
        .sign(new TextEncoder().encode(env.R2_PARENT_SECRET_ACCESS_KEY));
    const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(jwt));
    return {
        accessKeyId: env.R2_PARENT_ACCESS_KEY_ID,
        secretAccessKey: Array.from(new Uint8Array(digest), (byte) => byte.toString(16).padStart(2, "0")).join(""),
        sessionToken: btoa(`jwt/${jwt}`),
        endpoint: `https://${host}`,
        bucket: env.BUCKET,
        expiresAt: new Date(expires * 1000).toISOString(),
    };
}
