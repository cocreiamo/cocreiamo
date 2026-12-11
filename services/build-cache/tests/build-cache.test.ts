import { env, SELF } from "cloudflare:test";
import { decodeProtectedHeader, jwtVerify } from "jose";
import { describe, expect, test, vi } from "vitest";

import type { Answer } from "../src/types.ts";
import { ACTIONS, PREFIXES, TTL_SECONDS } from "../src/credentials.ts";
import { worker } from "../src/index.ts";
import { failedCondition } from "../src/writers.ts";
import writers from "../writers.json";
import { good, ISSUER, keys, strangerKey, token, tokenSignedWithPublicKey, unsignedToken } from "./tokens.ts";

const ADDRESS = "https://cache.example/credentials";
const service = worker(keys);

/** `bearer` is the token, or null for no header. */
const ask = (bearer: string | null, settings: Partial<Record<keyof Env, string | undefined>> = {}) =>
    service.fetch(new Request(ADDRESS, { method: "POST", headers: bearer === null ? {} : { Authorization: `Bearer ${bearer}` } }), {
        ...env,
        ...settings,
    } as Env);

const sign = (claims?: Record<string, unknown>, how?: Parameters<typeof token>[2]) => token(env.AUDIENCE, claims, how);

/** A token that says these claims in place of the good ones is refused, and the refusal names this claim. */
async function expectRefused(claims: Record<string, unknown>, condition: string) {
    const response = await ask(await sign(claims));
    const label = JSON.stringify(claims);
    expect(response.status, label).toBe(403);
    expect(await response.json(), label).toEqual({ error: "forbidden", condition });
}

const BAD_SIGNATURE = "ERR_JWS_SIGNATURE_VERIFICATION_FAILED";
const BAD_ALGORITHM = "ERR_JOSE_ALG_NOT_ALLOWED";
const BAD_CLAIM = "ERR_JWT_CLAIM_VALIDATION_FAILED";

/** `reason` is the fault the verifier names. */
async function expectUnauthorized(bearer: string, reason: string, label: string, claim?: string) {
    const response = await ask(bearer);
    expect(response.status, label).toBe(401);
    expect(await response.json(), label).toEqual(claim ? { error: "unauthorized", reason, claim } : { error: "unauthorized", reason });
}

async function innerToken(response: Response) {
    const { sessionToken } = (await response.json()) as Answer;
    const text = atob(sessionToken);
    expect(text.startsWith("jwt/")).toBe(true);
    return text.slice("jwt/".length);
}

describe("asking", () => {
    test("test_only_credentials_request_answered", async () => {
        const bearer = await sign();
        expect((await ask(bearer)).status).toBe(200);
        for (const path of ["/", "/credentials/", "/credentials/x", "/Credentials"]) {
            const response = await service.fetch(
                new Request(new URL(path, ADDRESS), { method: "POST", headers: { Authorization: `Bearer ${bearer}` } }),
                env,
            );
            expect(response.status, path).toBe(404);
        }
        for (const method of ["GET", "HEAD", "PUT", "DELETE", "OPTIONS"]) {
            const response = await service.fetch(new Request(ADDRESS, { method, headers: { Authorization: `Bearer ${bearer}` } }), env);
            expect(response.status, method).toBe(405);
            expect(response.headers.get("Allow"), method).toBe("POST");
            expect(response.headers.get("Access-Control-Allow-Origin"), method).toBeNull();
        }
        // The Worker as it is deployed, with the keys of the hosting platform: these never reach them.
        expect((await SELF.fetch("https://cache.example/")).status).toBe(404);
        expect((await SELF.fetch(ADDRESS)).status).toBe(405);
        expect((await SELF.fetch(ADDRESS, { method: "POST" })).status).toBe(401);
    });

    test("test_token_required", async () => {
        expect((await ask(await sign())).status).toBe(200);
        const absent = await ask(null);
        expect(absent.status).toBe(401);
        expect(absent.headers.get("WWW-Authenticate")).toBe("Bearer");
        const bearer = await sign();
        for (const header of [
            "",
            bearer,
            `Basic ${bearer}`,
            `Bearer`,
            `Bearer ${bearer} ${bearer}`,
            "Bearer not-a-token",
            "Bearer a.b.c",
        ]) {
            const response = await service.fetch(new Request(ADDRESS, { method: "POST", headers: { Authorization: header } }), env);
            expect(response.status, header.slice(0, 20)).toBe(401);
        }
    });

    test("test_token_signed_by_hosting_platform", async () => {
        expect((await ask(await sign())).status).toBe(200);
        await expectUnauthorized(await sign({}, { key: strangerKey }), BAD_SIGNATURE, "signed by another key");
        await expectUnauthorized(unsignedToken(env.AUDIENCE), BAD_ALGORITHM, "not signed");
        await expectUnauthorized(await tokenSignedWithPublicKey(env.AUDIENCE), BAD_ALGORITHM, "signed with a shared secret");
        const [head, , signature] = (await sign()).split(".");
        const [, body] = (await sign({ ref: "refs/heads/other" })).split(".");
        await expectUnauthorized(`${head}.${body}.${signature}`, BAD_SIGNATURE, "claims changed after signing");
    });

    test("test_token_issued_for_this_service", async () => {
        expect((await ask(await sign())).status).toBe(200);
        await expectUnauthorized(await sign({}, { issuer: "https://token.example" }), BAD_CLAIM, "another issuer", "iss");
        await expectUnauthorized(await sign({}, { issuer: `${ISSUER}/` }), BAD_CLAIM, "an issuer that only resembles", "iss");
        await expectUnauthorized(await token("https://github.com/cocreiamo"), BAD_CLAIM, "the default audience", "aud");
        await expectUnauthorized(await token(`${env.AUDIENCE}/`), BAD_CLAIM, "an audience that only resembles", "aud");
        await expectUnauthorized(await token(""), BAD_CLAIM, "no audience", "aud");
    });

    test("test_token_within_its_validity", async () => {
        expect((await ask(await sign())).status).toBe(200);
        await expectUnauthorized(await sign({}, { expires: "-1m" }), "ERR_JWT_EXPIRED", "expired", "exp");
        await expectUnauthorized(await sign({}, { notBefore: "1m" }), BAD_CLAIM, "not yet valid", "nbf");
        await expectUnauthorized(await sign({}, { expires: null }), BAD_CLAIM, "without an expiry", "exp");
    });

    test("test_token_never_logged", async () => {
        const methods = ["log", "info", "warn", "error", "debug"] as const;
        const spies = methods.map((method) => vi.spyOn(console, method).mockImplementation(() => {}));
        const tokens = [await sign(), await sign({ ref: "refs/heads/other" }), await sign({}, { key: strangerKey })];
        const answers = [];
        for (const bearer of tokens) answers.push(await (await ask(bearer)).text());
        const written = JSON.stringify(spies.map((spy) => spy.mock.calls));
        for (const bearer of tokens) {
            expect(written).not.toContain(bearer);
            expect(written).not.toContain(bearer.split(".")[1]);
            expect(answers.join()).not.toContain(bearer);
        }
        vi.restoreAllMocks();
    });

    test("test_missing_setting_refuses_everyone", async () => {
        const bearer = await sign();
        expect((await ask(bearer)).status).toBe(200);
        for (const name of ["AUDIENCE", "BUCKET", "R2_ACCOUNT_ID", "R2_PARENT_ACCESS_KEY_ID", "R2_PARENT_SECRET_ACCESS_KEY"] as const) {
            for (const value of [undefined, ""]) {
                const response = await ask(bearer, { [name]: value });
                expect(response.status, name).toBe(500);
                expect(await response.text(), name).not.toContain("sessionToken");
            }
        }
    });
});

describe("writers", () => {
    test("test_only_listed_repository_writes", async () => {
        expect((await ask(await sign())).status).toBe(200);
        await expectRefused({ repository_id: "1474297631" }, "repository_id");
        await expectRefused({ repository_id: Number(good.repository_id) }, "repository_id");
        await expectRefused({ repository_id: undefined }, "repository_id");
        await expectRefused({ repository_owner_id: "220197848" }, "repository_owner_id");
        await expectRefused({ repository_owner_id: undefined }, "repository_owner_id");
        await expectRefused({ repository: "stranger/cocreiamo" }, "repository");
        await expectRefused({ repository: "cocreiamo/other" }, "repository");
        await expectRefused({ repository: undefined }, "repository");
    });

    test("test_only_branch_change_or_schedule_writes", async () => {
        for (const event_name of ["push", "schedule"]) expect((await ask(await sign({ event_name }))).status, event_name).toBe(200);
        for (const event_name of ["pull_request", "pull_request_target", "workflow_run", "workflow_dispatch", "merge_group", "PUSH", ""]) {
            await expectRefused({ event_name }, "event_name");
        }
        await expectRefused({ event_name: undefined }, "event_name");
    });

    test("test_only_default_branch_writes", async () => {
        expect((await ask(await sign())).status).toBe(200);
        await expectRefused({ ref: "refs/heads/feature" }, "ref");
        await expectRefused({ ref: "refs/heads/main/x" }, "ref");
        await expectRefused({ ref: "refs/pull/1/merge" }, "ref");
        await expectRefused({ ref: "refs/tags/v1", ref_type: "tag" }, "ref");
        await expectRefused({ ref: undefined }, "ref");
        await expectRefused({ ref_type: "tag" }, "ref_type");
        await expectRefused({ ref_type: undefined }, "ref_type");
    });

    test("test_only_listed_workflow_writes", async () => {
        expect((await ask(await sign())).status).toBe(200);
        const other = "cocreiamo/cocreiamo/.github/workflows/other.yml@refs/heads/main";
        await expectRefused({ workflow_ref: other, job_workflow_ref: other }, "workflow_ref");
        const elsewhere = good.workflow_ref.replace("@refs/heads/main", "@refs/heads/feature");
        await expectRefused({ workflow_ref: elsewhere, job_workflow_ref: elsewhere }, "workflow_ref");
        const foreign = good.workflow_ref.replace("cocreiamo/cocreiamo/", "stranger/cocreiamo/");
        await expectRefused({ workflow_ref: foreign, job_workflow_ref: foreign }, "workflow_ref");
        await expectRefused({ workflow_ref: undefined }, "workflow_ref");
    });

    test("test_job_defined_by_listed_workflow", async () => {
        expect((await ask(await sign())).status).toBe(200);
        const reusable = "cocreiamo/.github/.github/workflows/check.yml@refs/heads/main";
        await expectRefused({ job_workflow_ref: reusable }, "job_workflow_ref");
        await expectRefused({ job_workflow_ref: "stranger/actions/.github/workflows/build.yml@refs/tags/v1" }, "job_workflow_ref");
        await expectRefused({ job_workflow_ref: undefined }, "job_workflow_ref");
        // A reusable workflow passes only once the entry of the repository lists it.
        const [firstWriter] = writers;
        if (!firstWriter) throw new Error("writers.json lists no writer");
        const claims = { ...good, job_workflow_ref: reusable };
        expect(failedCondition(claims, [{ ...firstWriter, reusable_workflow_refs: [reusable] }])).toBeNull();
        expect(failedCondition(claims, writers)).toBe("job_workflow_ref");
    });

    test("test_only_hosted_runner_writes", async () => {
        expect((await ask(await sign())).status).toBe(200);
        await expectRefused({ runner_environment: "self-hosted" }, "runner_environment");
        await expectRefused({ runner_environment: undefined }, "runner_environment");
    });

    test("test_refusal_names_failed_condition", async () => {
        const bearer = await sign({ event_name: "pull_request_target", runner_environment: "self-hosted" });
        const response = await ask(bearer);
        expect(response.status).toBe(403);
        expect(response.headers.get("Content-Type")).toBe("application/json");
        const text = await response.text();
        expect(JSON.parse(text)).toEqual({ error: "forbidden", condition: "event_name" });
        expect(text).not.toContain("pull_request_target");
        expect(text).not.toContain(bearer);
    });

    test("test_writers_list_well_formed", () => {
        expect(writers.length).toBeGreaterThan(0);
        expect(new Set(writers.map((writer) => writer.repository_id)).size).toBe(writers.length);
        for (const writer of writers) {
            expect(Object.keys(writer).toSorted()).toEqual([
                "repository",
                "repository_id",
                "repository_owner_id",
                "reusable_workflow_refs",
                "workflow_refs",
            ]);
            expect(writer.repository).toMatch(/^cocreiamo\/[A-Za-z0-9._-]+$/);
            expect(writer.repository_id).toMatch(/^[1-9][0-9]*$/);
            expect(writer.repository_owner_id).toMatch(/^[1-9][0-9]*$/);
            expect(writer.workflow_refs.length).toBeGreaterThan(0);
            for (const ref of writer.workflow_refs) {
                expect(ref.startsWith(`${writer.repository}/.github/workflows/`), ref).toBe(true);
                expect(ref).toMatch(/^[^@]+\.ya?ml@refs\/heads\/main$/);
            }
            expect(Array.isArray(writer.reusable_workflow_refs)).toBe(true);
            for (const ref of writer.reusable_workflow_refs as string[]) {
                expect(ref).toMatch(/^cocreiamo\/[^@]+\.ya?ml@refs\/heads\/main$/);
            }
        }
    });
});

describe("credentials", () => {
    test("test_writer_gets_temporary_credentials", async () => {
        const before = Math.floor(Date.now() / 1000);
        const response = await ask(await sign());
        expect(response.status).toBe(200);
        expect(response.headers.get("Content-Type")).toBe("application/json");
        const answer = (await response.clone().json()) as Answer;
        expect(Object.keys(answer).toSorted()).toEqual([
            "accessKeyId",
            "bucket",
            "endpoint",
            "expiresAt",
            "secretAccessKey",
            "sessionToken",
        ]);
        expect(answer.accessKeyId).toBe(env.R2_PARENT_ACCESS_KEY_ID);
        expect(answer.endpoint).toBe(`https://${env.R2_ACCOUNT_ID}.r2.cloudflarestorage.com`);
        expect(answer.bucket).toBe("build-cache");

        const jwt = await innerToken(response);
        const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(jwt));
        expect(answer.secretAccessKey).toBe([...new Uint8Array(digest)].map((byte) => byte.toString(16).padStart(2, "0")).join(""));

        expect(decodeProtectedHeader(jwt)).toEqual({ alg: "HS256", typ: "JWT" });
        const { payload } = await jwtVerify(jwt, new TextEncoder().encode(env.R2_PARENT_SECRET_ACCESS_KEY), { algorithms: ["HS256"] });
        const { iat = 0, exp = 0, ...rest } = payload;
        expect(rest).toEqual({
            bucket: "build-cache",
            actions: [
                "GetObject",
                "HeadObject",
                "PutObject",
                "CreateMultipartUpload",
                "UploadPart",
                "CompleteMultipartUpload",
                "AbortMultipartUpload",
            ],
            paths: { prefixPaths: ["ac/", "cas/", "mirror/"], objectPaths: [] },
            sub: env.R2_ACCOUNT_ID,
            iss: env.R2_PARENT_ACCESS_KEY_ID,
            aud: `${env.R2_ACCOUNT_ID}.r2.cloudflarestorage.com`,
        });
        expect(exp - iat).toBe(TTL_SECONDS);
        expect(TTL_SECONDS).toBe(3600);
        expect(iat).toBeGreaterThanOrEqual(before);
        expect(iat).toBeLessThanOrEqual(Math.floor(Date.now() / 1000));
        expect(answer.expiresAt).toBe(new Date(exp * 1000).toISOString());
    });

    test("test_credentials_never_list_or_delete", async () => {
        const { payload } = await jwtVerify(
            await innerToken(await ask(await sign())),
            new TextEncoder().encode(env.R2_PARENT_SECRET_ACCESS_KEY),
        );
        expect(payload.actions).toEqual(ACTIONS);
        // A scope is a preset of the storage that includes listing: only named actions are given.
        expect(payload).not.toHaveProperty("scope");
        expect(Object.isFrozen(ACTIONS) && Object.isFrozen(PREFIXES)).toBe(true);
        for (const action of ACTIONS) expect(action).not.toMatch(/List|Delete|Copy|Bucket/);
        for (const prefix of PREFIXES) expect(prefix).toMatch(/^[a-z]+\/$/);
    });

    test("test_parent_secret_never_leaves", async () => {
        const secret = env.R2_PARENT_SECRET_ACCESS_KEY;
        expect(secret.length).toBeGreaterThan(0);
        const bearers = [await sign(), await sign({ ref: "refs/heads/other" }), await sign({}, { key: strangerKey }), null];
        for (const bearer of bearers) {
            const response = await ask(bearer);
            const text = await response.text();
            expect(text).not.toContain(secret);
            expect(text).not.toContain(btoa(secret));
            expect(JSON.stringify([...response.headers])).not.toContain(secret);
        }
        const jwt = await innerToken(await ask(await sign()));
        expect(atob((jwt.split(".")[1] ?? "").replaceAll("-", "+").replaceAll("_", "/"))).not.toContain(secret);
    });

    test("test_no_response_stored", async () => {
        const bearer = await sign();
        const responses = [
            await ask(bearer),
            await ask(await sign({ ref: "refs/heads/other" })),
            await ask(null),
            await ask(bearer, { BUCKET: "" }),
            await service.fetch(new Request(ADDRESS), env),
            await service.fetch(new Request("https://cache.example/", { method: "POST" }), env),
        ];
        expect(responses.map((response) => response.status)).toEqual([200, 403, 401, 500, 405, 404]);
        for (const response of responses) expect(response.headers.get("Cache-Control"), String(response.status)).toBe("no-store");
    });
});

describe("cache", () => {
    const CACHE_ADDRESS = "https://cache.example";
    const content = new TextEncoder().encode("an output of an action");
    const digestOf = async (bytes: Uint8Array) =>
        [...new Uint8Array(await crypto.subtle.digest("SHA-256", bytes))].map((byte) => byte.toString(16).padStart(2, "0")).join("");

    /** `bearer` is the token, or null for no header. */
    const send = (
        method: string,
        path: string,
        bearer: string | null,
        body?: Uint8Array,
        settings: Partial<Record<keyof Env, string | undefined>> = {},
    ) =>
        service.fetch(
            new Request(new URL(path, CACHE_ADDRESS), {
                method,
                headers: bearer === null ? {} : { Authorization: `Bearer ${bearer}` },
                ...(body ? { body } : {}),
            }),
            { ...env, ...settings } as Env,
        );

    test("test_cache_entry_read_by_anyone", async () => {
        const hash = await digestOf(content);
        expect((await send("GET", `/cas/${hash}`, null)).status).toBe(404);
        expect((await send("HEAD", `/cas/${hash}`, null)).status).toBe(404);
        expect((await send("PUT", `/cas/${hash}`, await sign(), content)).status).toBe(200);
        const read = await send("GET", `/cas/${hash}`, null);
        expect(read.status).toBe(200);
        expect(new Uint8Array(await read.arrayBuffer())).toEqual(content);
        const head = await send("HEAD", `/cas/${hash}`, null);
        expect(head.status).toBe(200);
        expect(head.headers.get("Content-Length")).toBe(String(content.length));
        for (const path of [`/cas/${hash.toUpperCase()}`, `/cas/${hash}/`, `/cas/${hash.slice(1)}`, `/mirror/${hash}`, "/ac/"]) {
            expect((await send("GET", path, null)).status, path).toBe(404);
        }
        for (const method of ["POST", "DELETE", "PATCH"]) {
            const response = await send(method, `/ac/${hash}`, await sign());
            expect(response.status, method).toBe(405);
            expect(response.headers.get("Allow"), method).toBe("GET, HEAD, PUT");
        }
    });

    test("test_only_writer_stores_cache_entry", async () => {
        const hash = await digestOf(new TextEncoder().encode("a record of an action"));
        const record = new TextEncoder().encode("a record of an action");
        const refused: [string | null, number][] = [
            [null, 401],
            ["not-a-token", 401],
            [await sign({}, { key: strangerKey }), 401],
            [await sign({ event_name: "pull_request" }), 403],
            [await sign({ event_name: "merge_group", ref: "refs/heads/gh-readonly-queue/main/pr-1-0" }), 403],
            [await sign({ ref: "refs/heads/feature" }), 403],
        ];
        for (const [bearer, status] of refused) {
            const response = await send("PUT", `/ac/${hash}`, bearer, record);
            expect(response.status, String(bearer).slice(0, 20)).toBe(status);
            expect((await send("GET", `/ac/${hash}`, null)).status).toBe(404);
        }
        for (const value of [undefined, ""]) {
            expect((await send("PUT", `/ac/${hash}`, await sign(), record, { AUDIENCE: value })).status).toBe(500);
        }
        expect((await send("GET", `/ac/${hash}`, null)).status).toBe(404);
        const stored = await send("PUT", `/ac/${hash}`, await sign(), record);
        expect(stored.status).toBe(200);
        expect(stored.headers.get("Cache-Control")).toBe("no-store");
        expect(new Uint8Array(await (await send("GET", `/ac/${hash}`, null)).arrayBuffer())).toEqual(record);
    });

    test("test_content_entry_matches_its_digest", async () => {
        const other = new TextEncoder().encode("something else");
        const hash = await digestOf(new TextEncoder().encode("what the key names"));
        const response = await send("PUT", `/cas/${hash}`, await sign(), other);
        expect(response.status).toBe(422);
        expect(await response.json()).toEqual({ error: "digest_mismatch" });
        expect((await send("GET", `/cas/${hash}`, null)).status).toBe(404);
        // The action cache is keyed by the digest of the action, not of the body: only a trusted writer stores it.
        expect((await send("PUT", `/ac/${hash}`, await sign(), other)).status).toBe(200);
    });
});
