// The provider side of the boundary with the shared site workflow: each
// interaction of the Pact the consumer wrote (services/sites/contracts) is
// replayed against the Worker in the Workers runtime, and the response must
// be the one the contract names. The Pact verifier needs an address to call
// and a token only these tests can sign, so the replay is done here.
import { env } from "cloudflare:test";
import { beforeEach, expect, test } from "vitest";

import { worker } from "../src/index.js";
import { keys, token } from "./tokens.js";

/** What the Worker is brought to for each state the contract names. */
const STATES = {
    "the repository of the request is the repository of a watched site": async () => {
        const entry = { repository: "cocreiamo/cocreiamo-www", bucket: "site-cocreiamo-www", binding: "SITE_COCREIAMO_WWW", status: true };
        await env.SITES.put("cocreiamo.com", JSON.stringify(entry), { metadata: entry });
    },
};

beforeEach(async () => {
    await env.DB.prepare("DELETE FROM configs").run();
    for (const key of (await env.SITES.list()).keys) await env.SITES.delete(key.name);
});

test("test_the_worker_answers_as_the_contracts_of_its_consumers_say", async () => {
    const contract = JSON.parse(env.CONTRACT_SITES_WORKFLOW);
    expect(contract.consumer.name).toBe("sites-workflow");
    expect(contract.interactions.length).toBeGreaterThan(0);

    for (const interaction of contract.interactions) {
        await env.DB.prepare("DELETE FROM configs").run();
        for (const state of interaction.providerStates ?? []) {
            expect(Object.keys(STATES), `the state ${state.name} has no setup`).toContain(state.name);
            await STATES[state.name]();
        }
        const { request, response } = interaction;
        const headers = Object.fromEntries(Object.entries(request.headers).map(([name, values]) => [name, values.join(", ")]));
        // The consumer's example of a token is replaced by a real one when its rule accepts the shape.
        const rule = request.matchingRules?.header?.Authorization?.matchers?.[0];
        expect(new RegExp(rule.regex).test(headers.Authorization), interaction.description).toBe(true);
        headers.Authorization = `Bearer ${await token(env.AUDIENCE)}`;

        const answered = await worker(keys).fetch(
            new Request(`https://status.cocreiamo.com${request.path}`, {
                method: request.method,
                headers,
                body: JSON.stringify(request.body.content),
            }),
            env,
        );

        expect(answered.status, interaction.description).toBe(response.status);
        for (const [name, values] of Object.entries(response.headers ?? {})) {
            expect(answered.headers.get(name), `${interaction.description}: ${name}`).toBe(values.join(", "));
        }
    }
});
