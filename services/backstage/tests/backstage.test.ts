import { readFileSync } from "node:fs";
import { resolve } from "node:path";

import { describe, expect, test } from "vitest";

import { ACCESS_HEADER, CONTAINER_ENV_NAMES, carriesAccessToken, containerEnv } from "../src/access.ts";
import { ALLOWED_ACTIONS, actionsOf, credentialFaults, databaseFaults, pluginsOf, signInFaults } from "./rules.ts";

const read = (path: string): string => readFileSync(resolve(import.meta.dirname, "..", path), "utf8");
const index = read("app/packages/backend/src/index.ts");
const config = read("app/app-config.yaml");
const template = read("templates/static-site/template.yaml");

describe("the portal", () => {
    test("test_every_request_without_an_access_token_is_refused", () => {
        expect(carriesAccessToken(new Headers({ [ACCESS_HEADER]: "a.b.c" }))).toBe(true);
        expect(carriesAccessToken(new Headers())).toBe(false);
    });
    test("test_every_request_without_an_access_token_is_refused_detects_violation", () => {
        expect(carriesAccessToken(new Headers({ [ACCESS_HEADER]: "" }))).toBe(false);
    });

    test("test_the_container_receives_only_the_names_backstage_reads", () => {
        const given = { ...Object.fromEntries(CONTAINER_ENV_NAMES.map((name) => [name, "x"])), UNRELATED_SECRET: "y" };
        expect(Object.keys(containerEnv(given)).toSorted()).toEqual([...CONTAINER_ENV_NAMES].toSorted());
        expect(containerEnv({ CLOUDFLARE_ACCESS_AUDIENCE: "" })).toEqual({});
    });
    test("test_the_container_receives_only_the_names_backstage_reads_detects_violation", () => {
        expect("UNRELATED_SECRET" in containerEnv({ UNRELATED_SECRET: "y" })).toBe(false);
        const referenced = new Set([...config.matchAll(/\$\{([A-Z0-9_]+)\}/g)].map((match) => match[1]));
        expect([...referenced].every((name) => (CONTAINER_ENV_NAMES as readonly (string | undefined)[]).includes(name))).toBe(true);
    });

    test("test_the_scaffolder_only_opens_pull_requests", () => {
        expect(actionsOf(template).every((action) => ALLOWED_ACTIONS.includes(action))).toBe(true);
        expect(actionsOf(template)).toContain("publish:github:pull-request");
    });
    test("test_the_scaffolder_only_opens_pull_requests_detects_violation", () => {
        const pushing = template.replace("publish:github:pull-request", "publish:github");
        expect(actionsOf(pushing).every((action) => ALLOWED_ACTIONS.includes(action))).toBe(false);
    });

    test("test_sign_in_is_cloudflare_access_alone", () => {
        expect(signInFaults(pluginsOf(index))).toEqual([]);
    });
    test("test_sign_in_is_cloudflare_access_alone_detects_violation", () => {
        const guest = pluginsOf(`${index}\nbackend.add(import('@backstage/plugin-auth-backend-module-guest-provider'));`);
        expect(signInFaults(guest)).toEqual(["another provider: @backstage/plugin-auth-backend-module-guest-provider"]);
        expect(signInFaults([])).toEqual(["no Access provider"]);
    });

    test("test_the_database_is_throwaway", () => {
        expect(databaseFaults(config)).toEqual([]);
    });
    test("test_the_database_is_throwaway_detects_violation", () => {
        expect(databaseFaults(config.replace(":memory:", "/data/backstage.db"))).toEqual(["not in memory"]);
        expect(databaseFaults(config.replace("better-sqlite3", "pg"))).toEqual(["not SQLite"]);
    });

    test("test_the_credentials_are_read_by_name_only", () => {
        expect(credentialFaults(config)).toEqual([]);
    });
    test("test_the_credentials_are_read_by_name_only_detects_violation", () => {
        expect(credentialFaults(config.replace("${BACKSTAGE_GITHUB_APP_PRIVATE_KEY}", "-----BEGIN"))).toEqual([
            ".integrations.github[0].apps[0].privateKey",
        ]);
    });
});
