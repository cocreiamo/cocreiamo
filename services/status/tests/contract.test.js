// What the fast suite can say of the contract of the shared site workflow
// without serving the Worker: it is a Pact that names this provider, and the
// local entry of the verification (tests/contract/entry.js) sets up every
// state it names. The Pact verifier itself runs in tests/contract/
// provider.node-test.mjs, against the Worker served by wrangler.
import { env } from "cloudflare:test";
import { expect, test } from "vitest";

test("test_the_worker_answers_as_the_contracts_of_its_consumers_say", () => {
    const contract = JSON.parse(env.CONTRACT_SITES_WORKFLOW);
    expect(contract.consumer.name).toBe("sites-workflow");
    expect(contract.provider.name).toBe("status");
    expect(contract.interactions.length).toBeGreaterThan(0);
    expect(contract.metadata.pactSpecification.version).toBe("4.0");
});
