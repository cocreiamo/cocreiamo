// The token permissions given by the pipeline: the credential that changes tokens reaches the addresses of tokens only, and no token loses what it held.
import { expect } from "vitest";

import {
    apiOf,
    bootstrapCallFaults,
    type Call,
    keptEverything,
    parsePermissions,
    type Token,
    updateTokenPermissions,
} from "../../src/pipeline/update-token-permissions.ts";
import { fake, variant } from "./support.ts";

const ACCOUNT = "a".repeat(32);
const GROUP = "g-new";
const before: Token = {
    name: "plan",
    status: "active",
    policies: [
        {
            effect: "allow",
            resources: { [`com.cloudflare.api.account.${ACCOUNT}`]: "*" },
            permission_groups: [{ id: "g-old" }],
        },
    ],
};

/** The platform: tokens by id and the permission groups; it records what was written. */
function platform(options: { loses?: boolean } = {}) {
    let token: Token = structuredClone(before);
    const written: unknown[] = [];
    const answer = (url: string, init: RequestInit | undefined) => {
        const path = url.replace("https://api.cloudflare.com/client/v4", "");
        const method = init?.method ?? "GET";
        if (path === "/accounts")
            return { body: { success: true, result: [{ id: ACCOUNT }] } };
        if (path.endsWith("/tokens/verify"))
            return { body: { success: true, result: { id: "t1" } } };
        if (path.includes("/permission_groups"))
            return {
                body: {
                    success: true,
                    result: [
                        {
                            id: GROUP,
                            name: "Workers Scripts Write",
                            scopes: ["com.cloudflare.api.account"],
                        },
                    ],
                },
            };
        if (method === "PUT") {
            const sent = JSON.parse(String(init?.body)) as Token;
            written.push(sent);
            token = options.loses ? { ...sent, policies: [] } : sent;
            return { body: { success: true, result: token } };
        }
        return { body: { success: true, result: token } };
    };
    return { answer, written };
}

const LIST = "plan Workers Scripts Write\n";

function run(
    list: string,
    options: { loses?: boolean; bootstrap?: string } = {},
) {
    const p = platform(options);
    const f = fake({
        env: {
            CLOUDFLARE_API_TOKEN: "own",
            ...(options.bootstrap === ""
                ? {}
                : { CLOUDFLARE_BOOTSTRAP_TOKEN: "boot" }),
        },
        answer: p.answer,
    });
    f.write("secrets/token-permissions", list);
    return {
        f,
        p,
        done: () => updateTokenPermissions(f.context, apiOf(f.context, calls)),
    };
}
const calls: Call[] = [];

variant(
    "test_token_permissions_given_by_the_pipeline_read_back",
    async () => {
        calls.length = 0;
        const { f, p, done } = run(LIST);
        expect(await done()).toBe(0);
        expect(f.printed).toEqual([
            "plan: Workers Scripts Write to add",
            "plan: permissions added and read back",
        ]);
        expect(p.written).toHaveLength(1);
        expect(
            bootstrapCallFaults(calls, "boot", `/accounts/${ACCOUNT}/tokens`),
        ).toEqual([]);
        expect(JSON.stringify([...f.printed, ...f.errors])).not.toContain(
            "boot",
        );
    },
    async () => {
        calls.length = 0;
        const { f, done } = run(LIST, { loses: true });
        expect(await done()).toBe(1);
        expect(f.errors.join()).toContain(
            "the token is not what it was plus what was added",
        );
    },
);

// The requirement is `<'R42'> tokenPermissionsGivenByThePipeline`, which the generated list of names does not read yet; its two tests carry the literal titles of the model.
variant(
    "test_token_permissions_given_by_the_pipeline",
    () => {
        const given: Call[] = [
            { token: "boot", method: "GET", path: "/accounts/x/tokens/t1" },
        ];
        expect(
            bootstrapCallFaults(given, "boot", "/accounts/x/tokens"),
        ).toEqual([]);
    },
    () => {
        const given: Call[] = [
            { token: "boot", method: "GET", path: "/zones" },
            { token: "boot", method: "DELETE", path: "/accounts/x/tokens/t1" },
            {
                token: "boot",
                method: "PUT",
                path: "/accounts/x/tokens/t1/value",
            },
        ];
        expect(
            bootstrapCallFaults(given, "boot", "/accounts/x/tokens"),
        ).toEqual([
            "the credential that changes tokens is used elsewhere: GET /zones",
            "the credential that changes tokens does more than read and replace: DELETE /accounts/x/tokens/t1",
            "the credential that changes tokens replaces a value: /accounts/x/tokens/t1/value",
        ]);
    },
);

variant(
    "test_token_permissions_given_by_the_pipeline_list",
    () => {
        expect(
            parsePermissions(
                "# c\n\nplan Workers Scripts Write\napply D1 Write\n",
            ),
        ).toEqual([
            { role: "plan", name: "Workers Scripts Write" },
            { role: "apply", name: "D1 Write" },
        ]);
        expect(
            keptEverything(before, { ...before, policies: before.policies }, [
                { id: "g-old" },
            ]).kept,
        ).toBe(true);
    },
    () => {
        expect(() =>
            parsePermissions("someone Workers Scripts Write"),
        ).toThrow();
        expect(() => parsePermissions("apply")).toThrow();
        expect(
            keptEverything(before, { ...before, policies: [] }, []).kept,
        ).toBe(false);
        expect(
            keptEverything(before, { ...before, name: "other" }, []).same,
        ).toBe(false);
    },
);

variant(
    "test_token_permissions_given_by_the_pipeline_no_token",
    async () => {
        calls.length = 0;
        const { f, done } = run(LIST, { bootstrap: "" });
        expect(await done()).toBe(1);
        expect(f.errors.join()).toContain(
            "the token that changes tokens is not among the credentials",
        );
    },
    async () => {
        calls.length = 0;
        const { f, done } = run("# nothing\n");
        expect(await done()).toBe(0);
        expect(f.printed).toEqual(["no permission is declared"]);
    },
);
