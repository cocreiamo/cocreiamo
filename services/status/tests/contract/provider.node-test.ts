// The provider side of the boundary with the shared site workflow, with the
// official Pact verifier: the Worker is served locally by wrangler, and each
// interaction of the Pact the consumer wrote (services/sites/contracts) is
// sent to it over HTTP. The hosting platform's keys are replaced by a key pair
// made here, whose public part the local entry (entry.ts) is given; the Worker
// verifies the token exactly as it does in production.
import { commandRunner } from "../../../../shared/core/src/process.ts";
import { mkdtemp, rm } from "node:fs/promises";
import { tmpdir } from "node:os";
import { dirname, resolve } from "node:path";
import { after, before, test } from "node:test";
import { fileURLToPath } from "node:url";

import { Verifier } from "@pact-foundation/pact";
import { exportJWK, generateKeyPair, SignJWT } from "jose";
import { unstable_dev } from "wrangler";

const here = dirname(fileURLToPath(import.meta.url));
const config = resolve(here, "worker.contract.jsonc");
const run = (
    program: string,
    args: readonly string[],
    options: Parameters<typeof commandRunner.run>[2] = {},
): Promise<{ stdout: string }> => {
    const result = commandRunner.run(program, args, options);
    return result.status === 0
        ? Promise.resolve({ stdout: result.stdout })
        : Promise.reject(new Error(`${program} failed: ${result.stderr}`));
};
const KEY_ID = "key-of-the-verification";
const AUDIENCE = "https://status.cocreiamo.com";

const { privateKey, publicKey } = await generateKeyPair("RS256", { extractable: true });
const jwk = JSON.stringify({ ...(await exportJWK(publicKey)), kid: KEY_ID, alg: "RS256", use: "sig" });

/** The claims of a job of the shared site workflow, publishing the first site. */
const claims = {
    sub: "repo:cocreiamo/cocreiamo-www:ref:refs/heads/main",
    repository: "cocreiamo/cocreiamo-www",
    repository_owner: "cocreiamo",
    repository_owner_id: "220197847",
    event_name: "push",
    ref: "refs/heads/main",
    ref_type: "branch",
    workflow_ref: "cocreiamo/cocreiamo-www/.github/workflows/ci.yml@refs/heads/main",
    job_workflow_ref: "cocreiamo/cocreiamo/.github/workflows/site.yml@0123456789abcdef0123456789abcdef01234567",
    runner_environment: "github-hosted",
};

const bearer = () =>
    new SignJWT(claims)
        .setProtectedHeader({ alg: "RS256", typ: "JWT", kid: KEY_ID })
        .setIssuer("https://token.actions.githubusercontent.com")
        .setAudience(AUDIENCE)
        .setIssuedAt()
        .setExpirationTime("5m")
        .sign(privateKey);

let server: Awaited<ReturnType<typeof unstable_dev>>;
let storage = "";

before(async () => {
    storage = await mkdtemp(resolve(tmpdir(), "interfaces-status-"));
    await run("npx", ["wrangler", "d1", "migrations", "apply", "DB", "--local", "--config", config, "--persist-to", storage], {
        cwd: resolve(here, "../.."),
    });
    server = await unstable_dev(resolve(here, "entry.ts"), {
        config,
        local: true,
        persistTo: storage,
        vars: { TEST_JWK: jwk },
        experimental: { disableExperimentalWarning: true },
        logLevel: "error",
    });
});

after(async () => {
    await server?.stop();
    await rm(storage, { recursive: true, force: true });
});

test("the Worker answers as the contracts of its consumers say", async () => {
    await new Verifier({
        provider: "status",
        providerBaseUrl: `http://${server.address}:${server.port}`,
        pactUrls: [resolve(here, "../../../sites/contracts/sites-workflow-status.json")],
        stateHandlers: {
            "the repository of the request is the repository of a watched site": async () => {
                const response = await fetch(`http://${server.address}:${server.port}/_pact/state`, {
                    method: "POST",
                    body: JSON.stringify({ state: "the repository of the request is the repository of a watched site" }),
                });
                if (response.status !== 204) throw new Error(`the state was not set: ${await response.text()}`);
            },
        },
        // The consumer's example of a token is replaced by one the local entry accepts.
        requestFilter: (request: { headers: Record<string, string> }, _response: unknown, next: (error?: unknown) => void) => {
            bearer().then((token) => {
                request.headers.authorization = `Bearer ${token}`;
                // The Worker answers at the name of a status page: the request names it.
                request.headers.host = "status.cocreiamo.com";
                next();
            }, next);
        },
        logLevel: "warn",
    }).verifyProvider();
});
