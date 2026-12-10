// Gives the pipeline's own tokens of the edge platform the permissions listed in secrets/token-permissions;
// no value is printed or written.
//
// Run by the job that applies, the only identity that can decrypt the token that changes tokens.
// That token changes tokens and nothing else: every resource is changed by the token that applies.
//
// An update replaces the whole of a token, so each one is read, sent back as it was with the missing
// permissions added, and read again: a token that lost anything fails the run before anything is
// applied with it.
import { existsSync, readFileSync } from "node:fs";
import { join } from "node:path";

import { type Context, finish, refuse } from "./context.ts";
import { credentials, signIn } from "./lib.ts";

export const API = "https://api.cloudflare.com/client/v4";
const ACCOUNT_SCOPE = "com.cloudflare.api.account";

export type Role = "plan" | "apply";
export interface Wanted {
    readonly role: Role;
    readonly name: string;
}

/** The permissions the list states; a line that is not one is a refusal. */
export function parsePermissions(text: string): Wanted[] {
    const wanted: Wanted[] = [];
    for (const line of text.split("\n")) {
        if (/^\s*(#|$)/.test(line)) continue;
        const match = /^\s*(\S+)\s*(.*?)\s*$/.exec(line);
        const role = match?.[1] ?? "";
        const name = match?.[2] ?? "";
        if (
            !/^(plan|apply)$/.test(role) ||
            !/^[A-Za-z0-9][A-Za-z0-9 ]*$/.test(name)
        )
            refuse(1, "not a permission of a token: refused");
        wanted.push({ role: role as Role, name });
    }
    return wanted;
}

interface Policy {
    effect: string;
    resources: Record<string, string>;
    permission_groups: { id: string }[];
}

export interface Token {
    name?: string;
    status?: string;
    policies: Policy[];
    condition?: unknown;
    expires_on?: unknown;
    not_before?: unknown;
}

/** The permission groups an allow policy of the token holds. */
export const heldBy = (token: Token): string[] => [
    ...new Set(
        token.policies
            .filter((policy) => policy.effect === "allow")
            .flatMap((policy) =>
                policy.permission_groups.map((group) => group.id),
            ),
    ),
];

/** What a token is sent back as: what the platform takes of what it gave, with the missing permissions added in one policy. */
export function sentBack(
    token: Token,
    account: string,
    missing: readonly { id: string }[],
): Token {
    return {
        name: token.name as string,
        status: token.status as string,
        policies: [
            ...token.policies.map((policy) => ({
                effect: policy.effect,
                resources: policy.resources,
                permission_groups: policy.permission_groups.map((group) => ({
                    id: group.id,
                })),
            })),
            {
                effect: "allow",
                resources: { [`${ACCOUNT_SCOPE}.${account}`]: "*" },
                permission_groups: [...missing],
            },
        ],
        ...(token.condition ? { condition: token.condition } : {}),
        ...(token.expires_on ? { expires_on: token.expires_on } : {}),
        ...(token.not_before ? { not_before: token.not_before } : {}),
    };
}

const descriptive = (token: Token): string =>
    JSON.stringify([
        token.name ?? null,
        token.status ?? null,
        token.condition ?? null,
        token.expires_on ?? null,
        token.not_before ?? null,
    ]);

/** Whether the token read back is what it was plus what was added, and nothing else changed. */
export function keptEverything(
    before: Token,
    after: Token,
    missing: readonly { id: string }[],
): { kept: boolean; same: boolean } {
    const heldAfter = new Set(heldBy(after));
    const expected = [...heldBy(before), ...missing.map((group) => group.id)];
    return {
        kept: expected.every((id) => heldAfter.has(id)),
        same: descriptive(before) === descriptive(after),
    };
}

export interface Call {
    readonly token: string;
    readonly method: string;
    readonly path: string;
}

/** What the credential that changes tokens may reach: the addresses of tokens only, read or replaced, never removed or given a new value. */
export function bootstrapCallFaults(
    calls: readonly Call[],
    bootstrap: string,
    tokens: string,
): string[] {
    return calls
        .filter((call) => call.token === bootstrap)
        .flatMap((call) => {
            const faults: string[] = [];
            if (!call.path.startsWith(tokens))
                faults.push(
                    `the credential that changes tokens is used elsewhere: ${call.method} ${call.path}`,
                );
            if (!["GET", "PUT"].includes(call.method))
                faults.push(
                    `the credential that changes tokens does more than read and replace: ${call.method} ${call.path}`,
                );
            if (call.path.includes("/value"))
                faults.push(
                    `the credential that changes tokens replaces a value: ${call.path}`,
                );
            return faults;
        });
}

export interface Api {
    call(
        token: string,
        method: string,
        path: string,
        body?: unknown,
    ): Promise<{ result: unknown }>;
}

/** A call to the API: the answer, or a failure that names the call and never the token. */
export function apiOf(context: Context, record: Call[] = []): Api {
    return {
        async call(token, method, path, body) {
            record.push({ token, method, path });
            let answer: { success?: unknown; result?: unknown } = {};
            try {
                const response = await context.fetch(`${API}${path}`, {
                    method,
                    headers: {
                        Authorization: `Bearer ${token}`,
                        "Content-Type": "application/json",
                    },
                    ...(body === undefined
                        ? {}
                        : { body: JSON.stringify(body) }),
                });
                answer = (await response.json()) as typeof answer;
            } catch {
                answer = {};
            }
            if (answer.success !== true)
                refuse(1, `${method} ${path.split("?")[0] ?? ""}: refused`);
            return { result: answer.result };
        },
    };
}

export function updateTokenPermissions(
    context: Context,
    api: Api = apiOf(context),
): Promise<number> {
    return finish(context, async () => {
        const list = join(context.root, "secrets", "token-permissions");
        const text = existsSync(list) ? readFileSync(list, "utf8") : "";
        if (!text.split("\n").some((line) => !/^\s*(#|$)/.test(line))) {
            context.out("no permission is declared");
            return 0;
        }
        const wantedAll = parsePermissions(text);
        signIn(context);
        credentials(context, "plan");
        const tokenPlan = context.env["CLOUDFLARE_API_TOKEN"] ?? "";
        credentials(context, "apply");
        const tokenApply = context.env["CLOUDFLARE_API_TOKEN"] ?? "";
        const bootstrap = context.env["CLOUDFLARE_BOOTSTRAP_TOKEN"] ?? "";
        if (bootstrap === "")
            refuse(
                1,
                "CLOUDFLARE_BOOTSTRAP_TOKEN: the token that changes tokens is not among the credentials",
            );

        const accounts = (await api.call(tokenApply, "GET", "/accounts"))
            .result as { id?: string }[];
        const account = accounts[0]?.id ?? "";
        if (!/^[0-9a-f]{32}$/.test(account))
            refuse(1, "the account could not be read");
        const tokens = `/accounts/${account}/tokens`;

        for (const role of ["plan", "apply"] as const) {
            const wanted = wantedAll
                .filter((w) => w.role === role)
                .map((w) => w.name);
            if (wanted.length === 0) continue;
            const own = role === "plan" ? tokenPlan : tokenApply;
            const id = (
                (await api.call(own, "GET", `${tokens}/verify`)).result as {
                    id: string;
                }
            ).id;
            const before = (await api.call(bootstrap, "GET", `${tokens}/${id}`))
                .result as Token;

            const missing: { id: string }[] = [];
            for (const name of wanted) {
                const found = (
                    await api.call(
                        bootstrap,
                        "GET",
                        `${tokens}/permission_groups?name=${name.replaceAll(" ", "%20")}`,
                    )
                ).result as { id: string; name: string; scopes: string[] }[];
                const group = found.filter((g) => g.name === name);
                // Only a permission of the account is added here: one of a zone or of a bucket needs
                // its resources named, which this list cannot.
                const [only] = group;
                if (
                    group.length !== 1 ||
                    only === undefined ||
                    !only.scopes.includes(ACCOUNT_SCOPE)
                )
                    refuse(
                        1,
                        `${role}: ${name} is not one permission of the account`,
                    );
                if (heldBy(before).includes(only.id)) {
                    context.out(`${role}: ${name} already held`);
                } else {
                    missing.push({ id: only.id });
                    context.out(`${role}: ${name} to add`);
                }
            }
            if (missing.length === 0) continue;

            await api.call(
                bootstrap,
                "PUT",
                `${tokens}/${id}`,
                sentBack(before, account, missing),
            );
            const after = (await api.call(bootstrap, "GET", `${tokens}/${id}`))
                .result as Token;
            const { kept, same } = keptEverything(before, after, missing);
            if (!kept || !same)
                refuse(
                    1,
                    `${role}: the token is not what it was plus what was added; nothing is applied with it`,
                );
            context.out(`${role}: permissions added and read back`);
        }
        return 0;
    });
}
