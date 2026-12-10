import type { JWTPayload } from "jose";
import { createLocalJWKSet, exportJWK, exportSPKI, generateKeyPair, SignJWT } from "jose";

import writers from "../writers.json";

export const ISSUER = "https://token.actions.githubusercontent.com";
const KEY_ID = "key-of-the-tests";

const platform = await generateKeyPair("RS256", { extractable: true });
const stranger = await generateKeyPair("RS256", { extractable: true });

/** The keys of the hosting platform as the Worker is given them: the tests' own, never fetched. */
export const keys = createLocalJWKSet({ keys: [{ ...(await exportJWK(platform.publicKey)), kid: KEY_ID, alg: "RS256", use: "sig" }] });

export const strangerKey = stranger.privateKey;

const [writer] = writers;
if (!writer) throw new Error("writers.json lists no writer");

/** What the token of a job that may write says. */
export const good = {
    sub: `repo:${writer.repository}:ref:refs/heads/main`,
    repository: writer.repository,
    repository_id: writer.repository_id,
    repository_owner: "cocreiamo",
    repository_owner_id: writer.repository_owner_id,
    event_name: "push",
    ref: "refs/heads/main",
    ref_type: "branch",
    workflow_ref: writer.workflow_refs[0] as string,
    job_workflow_ref: writer.workflow_refs[0] as string,
    runner_environment: "github-hosted",
};

/**
 * A token signed like the hosting platform signs one. A claim given as
 * undefined is left out of the token.
 * `claims` replace those of the good token.
 */
export function token(
    audience: string,
    claims: Record<string, unknown> = {},
    {
        key = platform.privateKey,
        issuer = ISSUER,
        expires = "5m",
        notBefore,
    }: { key?: CryptoKey; issuer?: string; expires?: string | null; notBefore?: string } = {},
) {
    const jwt = new SignJWT({ ...good, ...claims })
        .setProtectedHeader({ alg: "RS256", typ: "JWT", kid: KEY_ID })
        .setIssuer(issuer)
        .setAudience(audience)
        .setIssuedAt();
    if (expires) jwt.setExpirationTime(expires);
    if (notBefore) jwt.setNotBefore(notBefore);
    return jwt.sign(key);
}

const encoded = (part: unknown) => btoa(JSON.stringify(part)).replaceAll("+", "-").replaceAll("/", "_").replaceAll("=", "");

/** The good claims with no signature at all. */
export function unsignedToken(audience: string) {
    const now = Math.floor(Date.now() / 1000);
    return `${encoded({ alg: "none", typ: "JWT" })}.${encoded({ ...good, iss: ISSUER, aud: audience, iat: now, exp: now + 300 })}.`;
}

/**
 * The good claims signed with a shared secret that anyone can compute: the
 * platform's public key.
 */
export async function tokenSignedWithPublicKey(audience: string) {
    const secret = new TextEncoder().encode(await exportSPKI(platform.publicKey));
    return new SignJWT(good satisfies JWTPayload)
        .setProtectedHeader({ alg: "HS256", typ: "JWT", kid: KEY_ID })
        .setIssuer(ISSUER)
        .setAudience(audience)
        .setIssuedAt()
        .setExpirationTime("5m")
        .sign(secret);
}
