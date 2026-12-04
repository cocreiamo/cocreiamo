import { env } from "cloudflare:test";
import { createLocalJWKSet, exportJWK, generateKeyPair } from "jose";
import { describe, expect, test } from "vitest";

import { temporaryCredentials, TTL_SECONDS } from "../src/credentials.js";
import { worker } from "../src/index.js";
import { keys, token } from "./tokens.js";

const ADDRESS = "https://cache.example/credentials";

/** @param {import("../src/types").Keys} source @param {string} bearer */
const ask = (source, bearer) =>
    worker(source).fetch(new Request(ADDRESS, { method: "POST", headers: { Authorization: `Bearer ${bearer}` } }), env);

describe("the keys of the hosting platform", () => {
    /** A key source that cannot be reached: a fault of the network, not of the token. */
    const unreachable = /** @type {import("../src/types").Keys} */ (
        /** @type {unknown} */ (
            async () => {
                throw new TypeError("fetch failed");
            }
        )
    );

    test("test_a_fault_of_the_network_is_not_answered_as_a_bad_token", async () => {
        // It is thrown and the platform answers 500: a 401 would tell a writer its token is bad.
        await expect(ask(unreachable, await token(env.AUDIENCE))).rejects.toThrow(TypeError);
    });

    test("test_a_fault_of_the_network_is_not_answered_as_a_bad_token_detects_violation", async () => {
        // A token the keys do refuse is answered 401: the two faults stay apart.
        expect((await ask(keys, "x.y.z")).status).toBe(401);
    });

    test("test_a_rotated_key_is_accepted_once_the_new_set_is_read", async () => {
        const rotated = await generateKeyPair("RS256", { extractable: true });
        const fresh = await exportJWK(rotated.publicKey);
        const bearer = await token(env.AUDIENCE, {}, { key: rotated.privateKey });
        // The token names the key id of the old set: the old keys do not know it.
        expect((await ask(keys, bearer)).status).toBe(401);
        const newSet = createLocalJWKSet({ keys: [{ ...fresh, kid: "key-of-the-tests", alg: "RS256", use: "sig" }] });
        expect((await ask(newSet, bearer)).status).toBe(200);
    });
});

describe("the credentials", () => {
    test("test_the_credentials_expire_exactly_one_ttl_after_the_moment_they_are_made", async () => {
        const now = 1_800_000_000;
        const answer = await temporaryCredentials(env, now);
        expect(Date.parse(answer.expiresAt) / 1000).toBe(now + TTL_SECONDS);
        const inner = atob(answer.sessionToken).slice("jwt/".length);
        const payload = JSON.parse(atob(inner.split(".")[1].replaceAll("-", "+").replaceAll("_", "/")));
        expect(payload.iat).toBe(now);
        expect(payload.exp).toBe(now + TTL_SECONDS);
    });

    test("test_a_token_about_to_expire_still_gets_the_whole_ttl", async () => {
        // The writer's token is valid for two more seconds; the credentials are not shortened to it.
        const valid = await token(env.AUDIENCE, {}, { expires: "2s" });
        const response = await ask(keys, valid);
        expect(response.status).toBe(200);
        const { expiresAt } = /** @type {import("../src/types").Answer} */ (await response.json());
        expect(Date.parse(expiresAt) - Date.now()).toBeGreaterThan((TTL_SECONDS - 5) * 1000);
    });
});
