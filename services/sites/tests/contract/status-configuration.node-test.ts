// The consumer side of the boundary between a publication and the status
// Worker: the last job of the shared site workflow runs `site status`, which
// sends the configuration of the status page with sendStatus. The test runs
// that function against a Pact mock server, and writes the contract to
// contracts/ where the provider verifies it (services/status/tests/contract/provider.node-test.ts).
import assert from "node:assert/strict";
import { appendFileSync, readFileSync } from "node:fs";
import { dirname, resolve } from "node:path";
import { test } from "node:test";
import { fileURLToPath } from "node:url";

import { MatchersV3, PactV4 } from "@pact-foundation/pact";

import { STATUS_AUDIENCE, STATUS_ORIGIN, sendStatus } from "../../src/status.ts";

const here = dirname(fileURLToPath(import.meta.url));
const action = readFileSync(resolve(here, "../../status/action.yml"), "utf8");

test("the action sends the configuration through the command, to the monitor the contract names", () => {
    assert.match(action, /bin\/site\.ts" status "\$SITE_DIRECTORY"/);
    assert.equal(STATUS_ORIGIN, "https://status.cocreiamo.com");
    assert.equal(STATUS_AUDIENCE, STATUS_ORIGIN);
});

test("the publication sends the configuration of the status page", async () => {
    const pact = new PactV4({
        consumer: "sites-workflow",
        provider: "status",
        dir: resolve(here, "../../contracts"),
        logLevel: "warn",
    });
    await pact
        .addInteraction()
        .given("the repository of the request is the repository of a watched site")
        .uponReceiving("the configuration of the status page of a site")
        .withRequest("POST", "/config", (request) => {
            request.headers({
                Authorization: MatchersV3.regex(/^Bearer \S+$/, "Bearer token-of-the-run"),
                "Content-Type": "application/json",
            });
            request.jsonBody({ name: "Example", paths: ["/"], expect: 200 });
        })
        .willRespondWith(204, (response) => {
            response.headers({ "Cache-Control": "no-store" });
        })
        .executeTest(async (server) => {
            await sendStatus({ name: "Example", paths: ["/"], expect: 200 }, "token-of-the-run", fetch, server.url);
        });
    // Pact writes the file without a final newline; the repository keeps one.
    appendFileSync(resolve(here, "../../contracts/sites-workflow-status.json"), "\n");
});
