// The entry the provider verification serves locally (worker.contract.jsonc):
// the Worker of src/index.ts as it is, given the public key of a key pair the
// verification generated in place of the keys of the hosting platform, and one
// route, /_pact/state, that puts the list of sites into the state a contract
// names. Neither exists in the deployed Worker, whose entry is src/index.ts.
import { createLocalJWKSet } from "jose";

import { worker } from "../../src/index.ts";

/** What the Worker is brought to for each state the contracts name. */
const STATES: Record<string, (env: Env) => Promise<void>> = {
    "the repository of the request is the repository of a watched site": async (env) => {
        const entry = { repository: "cocreiamo/cocreiamo-www", bucket: "site-cocreiamo-www", binding: "SITE_COCREIAMO_WWW", status: true };
        await env.SITES.put("cocreiamo.com", JSON.stringify(entry), { metadata: entry });
    },
};

export default {
    async fetch(request: Request, env: Env & { TEST_JWK: string }): Promise<Response> {
        if (new URL(request.url).pathname === "/_pact/state") {
            const { state } = (await request.json()) as { state: string };
            const setup = STATES[state];
            if (!setup) return new Response(`no setup for the state ${state}`, { status: 400 });
            for (const key of (await env.SITES.list()).keys) await env.SITES.delete(key.name);
            await env.DB.prepare("DELETE FROM configs").run();
            await setup(env);
            return new Response(null, { status: 204 });
        }
        return worker(createLocalJWKSet({ keys: [JSON.parse(env.TEST_JWK)] })).fetch(request, env);
    },
};
