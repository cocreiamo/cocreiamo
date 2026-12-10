// The consumer side of the boundary between a publication and the status
// Worker: the last job of the shared site workflow sends the configuration of
// the status page with curl. The test runs that request, as the workflow
// words it, against a Pact mock server, and writes the contract to
// contracts/ where the provider verifies it (services/status/tests/contract/provider.node-test.ts).
import assert from "node:assert/strict";
import { commandRunner } from "../../../../shared/core/src/process.ts";
import { appendFileSync, readFileSync } from "node:fs";
import { dirname, resolve } from "node:path";
import { test } from "node:test";
import { fileURLToPath } from "node:url";

import { MatchersV3, PactV4 } from "@pact-foundation/pact";

const here = dirname(fileURLToPath(import.meta.url));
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
const workflow = readFileSync(resolve(here, "../../../../.github/workflows/site.yml"), "utf8");

test("the workflow sends the configuration where and how the contract says", () => {
    assert.match(workflow, /-X POST/);
    assert.match(workflow, /-H "Content-Type: application\/json"/);
    assert.match(workflow, /https:\/\/status\.cocreiamo\.com\/config/);
    assert.match(workflow, /audience=https:\/\/status\.cocreiamo\.com/);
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
            const { stdout } = await run("curl", [
                "--fail-with-body",
                "--silent",
                "--show-error",
                "-X",
                "POST",
                "-H",
                "Authorization: Bearer token-of-the-run",
                "-H",
                "Content-Type: application/json",
                "--data",
                JSON.stringify({ name: "Example", paths: ["/"], expect: 200 }),
                `${server.url}/config`,
            ]);
            assert.equal(stdout, "");
        });
    // Pact writes the file without a final newline; the repository keeps one.
    appendFileSync(resolve(here, "../../contracts/sites-workflow-status.json"), "\n");
});
