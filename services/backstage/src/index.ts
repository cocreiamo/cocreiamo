import { Container, getContainer } from "@cloudflare/containers";

import { carriesAccessToken, containerEnv } from "./access.ts";

/** The one container of Backstage: it sleeps when unused, and its database is rebuilt from git when it wakes. */
export class Backstage extends Container<Env> {
    override defaultPort = 7007;
    override sleepAfter = "30m";

    constructor(ctx: DurableObjectState, env: Env) {
        super(ctx, env);
        this.envVars = containerEnv(env as unknown as Record<string, unknown>);
    }
}

export default {
    async fetch(request: Request, env: Env): Promise<Response> {
        // Cloudflare Access sits in front of this name; a request that reaches the Worker without its token did not pass it.
        if (!carriesAccessToken(request.headers)) return new Response("Forbidden", { status: 403 });
        return getContainer(env.BACKSTAGE).fetch(request);
    },
} satisfies ExportedHandler<Env>;
