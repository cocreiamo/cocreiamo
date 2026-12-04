import { createLocalJWKSet, exportJWK, exportSPKI, generateKeyPair, SignJWT } from "jose";

export const ISSUER = "https://token.actions.githubusercontent.com";
const KEY_ID = "key-of-the-tests";

const platform = await generateKeyPair("RS256", { extractable: true });
const stranger = await generateKeyPair("RS256", { extractable: true });

/** The keys of the hosting platform as the Worker is given them: the tests' own, never fetched. */
export const keys = createLocalJWKSet({ keys: [{ ...(await exportJWK(platform.publicKey)), kid: KEY_ID, alg: "RS256", use: "sig" }] });

export const strangerKey = stranger.privateKey;

/** What the token of a job of the shared site workflow, publishing the first site, says. */
export const good = {
    sub: "repo:cocreiamo/cocreiamo-www:ref:refs/heads/main",
    repository: "cocreiamo/cocreiamo-www",
    repository_owner: "cocreiamo",
    repository_owner_id: "220197847",
    event_name: "push",
    ref: "refs/heads/main",
    ref_type: "branch",
    workflow_ref: "cocreiamo/cocreiamo-www/.github/workflows/ci.yml@refs/heads/main",
    job_workflow_ref: "cocreiamo/cocreiamo/.github/workflows/site.yml@0123456789abcdef0123456789abcdef01234567",
    runner_environment: "github-hosted",
};

/**
 * A token signed like the hosting platform signs one. A claim given as
 * undefined is left out of the token.
 *
 * @param {string} audience
 * @param {Record<string, unknown>} [claims] replace those of the good token
 * @param {{ key?: CryptoKey, issuer?: string }} [how]
 */
export function token(audience, claims = {}, { key = platform.privateKey, issuer = ISSUER } = {}) {
    return new SignJWT({ ...good, ...claims })
        .setProtectedHeader({ alg: "RS256", typ: "JWT", kid: KEY_ID })
        .setIssuer(issuer)
        .setAudience(audience)
        .setIssuedAt()
        .setExpirationTime("5m")
        .sign(key);
}

/** @param {unknown} part */
const encoded = (part) => btoa(JSON.stringify(part)).replaceAll("+", "-").replaceAll("/", "_").replaceAll("=", "");

/** The good claims with no signature at all. @param {string} audience */
export function unsignedToken(audience) {
    const now = Math.floor(Date.now() / 1000);
    return `${encoded({ alg: "none", typ: "JWT" })}.${encoded({ ...good, iss: ISSUER, aud: audience, iat: now, exp: now + 300 })}.`;
}

/** The good claims signed with a shared secret anyone can compute: the platform's public key. @param {string} audience */
export async function tokenSignedWithPublicKey(audience) {
    const secret = new TextEncoder().encode(await exportSPKI(platform.publicKey));
    return new SignJWT(good)
        .setProtectedHeader({ alg: "HS256", typ: "JWT", kid: KEY_ID })
        .setIssuer(ISSUER)
        .setAudience(audience)
        .setIssuedAt()
        .setExpirationTime("5m")
        .sign(secret);
}
