// The client side of the remote cache of Bazel (services/build-cache, ADR 0002): which configuration
// of the root .bazelrc a hosted run takes, the answer of the credential helper Bazel asks before it
// writes, and the check that only the writing configuration uploads (requirement
// aPullRequestNeverWritesTheBuildCache).

/** The configurations of the root .bazelrc: every run reads; only a change of the default branch writes. */
export const REMOTE_CACHE = {
    read: "remote-cache",
    write: "remote-cache-write",
} as const;
export type RemoteCacheConfig =
    (typeof REMOTE_CACHE)[keyof typeof REMOTE_CACHE];

/** What a job of the default branch asks its token for: the audience the Worker verifies (services/workers.cue). */
export const AUDIENCE = "https://cache.cocreiamo.com";

/** The variables the hosting platform sets in every step of a run. */
export interface RunContext {
    readonly GITHUB_EVENT_NAME: string;
    readonly GITHUB_REF: string;
}

/**
 * The configuration a run takes: the writing one only for a push to the default branch, the one
 * event and ref whose token the Worker accepts; a pull request, the merge queue, a start by hand
 * and every other event read and upload nothing.
 */
export function remoteCacheConfig(run: RunContext): RemoteCacheConfig {
    return run.GITHUB_EVENT_NAME === "push" &&
        run.GITHUB_REF === "refs/heads/main"
        ? REMOTE_CACHE.write
        : REMOTE_CACHE.read;
}

/**
 * The options of a configuration of the root .bazelrc, a nested --config expanded in place, in the
 * order Bazel applies them.
 */
export function configOptions(bazelrc: string, config: string): string[] {
    const lines = rcLines(bazelrc);
    const expand = (name: string, seen: readonly string[]): string[] => {
        if (seen.includes(name))
            throw new Error(`.bazelrc: --config=${name} includes itself`);
        const options = lines
            .filter((line) => line.config === name)
            .flatMap((line) => line.options)
            .flatMap((option) =>
                option.startsWith("--config=")
                    ? expand(option.slice("--config=".length), [...seen, name])
                    : [option],
            );
        if (options.length === 0)
            throw new Error(`.bazelrc: no option of the configuration ${name}`);
        return options;
    };
    return expand(config, []);
}

/**
 * The lines a run adds to the user's .bazelrc, which Bazel reads after the one of the workspace: the
 * options of its configuration written out, not a --config, because Bazel refuses a --config the
 * workspace does not define and a run also queries older revisions (the comparison of the changes).
 */
export function bazelrcLines(bazelrc: string, run: RunContext): string {
    return configOptions(bazelrc, remoteCacheConfig(run))
        .map((option) => `common ${option}\n`)
        .join("");
}

/** The answer of a credential helper, as Bazel reads it (the credential helper specification). */
export interface HelperAnswer {
    readonly headers: Record<string, string[]>;
    readonly expires?: string;
}

/** Where a job asks the hosting platform for its token; both are absent in a job without `id-token: write`. */
export interface TokenRequest {
    readonly ACTIONS_ID_TOKEN_REQUEST_URL?: string;
    readonly ACTIONS_ID_TOKEN_REQUEST_TOKEN?: string;
}

/** The moment a token stops being valid, from its `exp` claim; the token itself was verified by its issuer. */
export function expiryOf(token: string): string | undefined {
    const payload = token.split(".")[1];
    if (!payload) return undefined;
    const claims: unknown = JSON.parse(
        Buffer.from(payload, "base64url").toString("utf8"),
    );
    if (
        typeof claims !== "object" ||
        claims === null ||
        !("exp" in claims) ||
        typeof claims.exp !== "number"
    )
        return undefined;
    // A minute early, so Bazel never presents a token that expires on the way.
    // Bazel parses only yyyy-MM-dd'T'HH:mm:ssXXX: a fraction of a second is "error parsing output".
    return new Date((claims.exp - 60) * 1000)
        .toISOString()
        .replace(/\.\d+Z$/, "Z");
}

/**
 * The headers Bazel presents to the cache. Without a way to ask for a token the answer is no header:
 * the write is then refused and Bazel goes on with what it built, which is what a reading run does.
 */
export async function helperAnswer(
    request: TokenRequest,
    fetchJson: (url: string, bearer: string) => Promise<unknown>,
): Promise<HelperAnswer> {
    const url = request.ACTIONS_ID_TOKEN_REQUEST_URL;
    const bearer = request.ACTIONS_ID_TOKEN_REQUEST_TOKEN;
    if (!url || !bearer) return { headers: {} };
    const answer = await fetchJson(
        `${url}&audience=${encodeURIComponent(AUDIENCE)}`,
        bearer,
    );
    if (
        typeof answer !== "object" ||
        answer === null ||
        !("value" in answer) ||
        typeof answer.value !== "string"
    )
        throw new Error(
            "the token service of the hosting platform answered without a value",
        );
    const expires = expiryOf(answer.value);
    return {
        headers: { Authorization: [`Bearer ${answer.value}`] },
        ...(expires ? { expires } : {}),
    };
}

/** A line of a .bazelrc: the command, its configuration when it has one, and its options. */
interface RcLine {
    readonly config: string | null;
    readonly options: readonly string[];
}

function rcLines(text: string): RcLine[] {
    return text
        .split("\n")
        .map((line) => line.trim())
        .filter((line) => line !== "" && !line.startsWith("#"))
        .map((line) => {
            const [head = "", ...options] = line.split(/\s+/);
            const colon = head.indexOf(":");
            return {
                config: colon < 0 ? null : head.slice(colon + 1),
                options,
            };
        });
}

const UPLOADS = /^--remote_upload_local_results(=(true|1|yes))?$/;
const NO_UPLOAD =
    /^--(remote_upload_local_results=(false|0|no)|noremote_upload_local_results)$/;

/**
 * Every way the .bazelrc would let a run that is not a change of the default branch write the cache:
 * a remote cache, a credential helper or an upload outside the two configurations, a reading
 * configuration that does not turn the upload off, or uploads turned on outside the writing one.
 */
export function uploadFaults(bazelrc: string): string[] {
    const faults: string[] = [];
    const lines = rcLines(bazelrc);
    for (const { config, options } of lines) {
        for (const option of options) {
            const where = config ?? "every run";
            if (UPLOADS.test(option) && config !== REMOTE_CACHE.write)
                faults.push(
                    `${where}: ${option} uploads outside ${REMOTE_CACHE.write}`,
                );
            if (
                /^--(remote_cache|credential_helper)=/.test(option) &&
                config !== REMOTE_CACHE.read &&
                config !== REMOTE_CACHE.write
            )
                faults.push(
                    `${where}: ${option} is outside ${REMOTE_CACHE.read} and ${REMOTE_CACHE.write}`,
                );
        }
    }
    const read = lines
        .filter((line) => line.config === REMOTE_CACHE.read)
        .flatMap((line) => line.options);
    if (!read.some((option) => option.startsWith("--remote_cache=")))
        faults.push(`${REMOTE_CACHE.read}: names no --remote_cache`);
    if (!read.some((option) => NO_UPLOAD.test(option)))
        faults.push(
            `${REMOTE_CACHE.read}: does not set --remote_upload_local_results=false`,
        );
    return faults;
}

/**
 * The answer Bazel can always read: when the token cannot be had, no header, so the write is refused
 * and the build goes on (an unreachable cache is a miss, never a failure); a helper that threw left
 * Bazel with an empty output and failed the build with "error parsing output".
 */
export async function helperAnswerOrNone(
    request: TokenRequest,
    fetchJson: (url: string, bearer: string) => Promise<unknown>,
    warn: (message: string) => void,
): Promise<HelperAnswer> {
    try {
        return await helperAnswer(request, fetchJson);
    } catch (error) {
        warn(error instanceof Error ? error.message : String(error));
        return { headers: {} };
    }
}
