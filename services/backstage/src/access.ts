/** The header Cloudflare Access adds to a request it let through: the token Backstage verifies again. */
export const ACCESS_HEADER = "Cf-Access-Jwt-Assertion";

/** Whether a request carries an Access token; the signature is verified by Backstage, which holds the audience. */
export function carriesAccessToken(headers: Headers): boolean {
    return (headers.get(ACCESS_HEADER) ?? "") !== "";
}

/** The environment the container is started with: every name Backstage reads, from the secrets of the Worker, by name. */
export const CONTAINER_ENV_NAMES = [
    "BACKSTAGE_BASE_URL",
    "BACKSTAGE_GITHUB_APP_ID",
    "BACKSTAGE_GITHUB_APP_CLIENT_ID",
    "BACKSTAGE_GITHUB_APP_CLIENT_SECRET",
    "BACKSTAGE_GITHUB_APP_PRIVATE_KEY",
    "BACKSTAGE_GITHUB_APP_WEBHOOK_SECRET",
    "CLOUDFLARE_ACCESS_TEAM_NAME",
    "CLOUDFLARE_ACCESS_AUDIENCE",
] as const;

/** What the container receives: the names above that the Worker has, and nothing else. */
export function containerEnv(env: Record<string, unknown>): Record<string, string> {
    const out: Record<string, string> = {};
    for (const name of CONTAINER_ENV_NAMES) {
        const value = env[name];
        if (typeof value === "string" && value !== "") out[name] = value;
    }
    return out;
}
