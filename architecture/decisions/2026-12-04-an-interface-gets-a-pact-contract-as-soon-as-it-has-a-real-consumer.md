---
id: "2026-12-04-an-interface-gets-a-pact-contract-as-soon-as-it-has-a-real-consumer"
date: "2026-12-04"
decided: "An interface between our own components gets a Pact contract as soon as it has a real consumer of ours, the contract kept as a file in the repository with no broker. The provider verifies it with the official Pact verifier against the provider served locally, not with a replay of our own. For the configuration of a status page, sent by the shared site workflow to the status Worker, the verification runs in the tests of the status service and in interfaces:test: wrangler serves the Worker with an entry of the tests, which is given the public key of a key pair the verification generates, and the verifier signs the token with the private key, so the Worker checks the token as in production and is not weakened. This replaces the replay inside the Workers runtime that the decision 2026-12-04-every-boundary-between-components-is-declared-and-has-a-contract-test described as an alternative to the verifier. Wiring the outputs of one infrastructure unit into another is not done for now; a design study of the tenant as the unit comes separately."
words: "si per [contracts as soon as a real consumer exists] ma per quello vero che abbiamo già preferirei subito ora pact cosi cementiamo che usiamo ciò"
supersedes: none
authorises: []
scope: "the monorepo cocreiamo/cocreiamo"
class: "none: no standing authorisation is granted"
end: "until revoked"
alternatives:
  - "Keep the replay of the Pact inside the Workers runtime: it needs no local server, but it is our own reading of the contract and does not exercise the official verifier, so it would not cement the use of Pact."
  - "Wait for a second consumer before a Pact exists for any interface: the interfaces of the sites Worker and of the build cache have no caller of ours in the repository yet, so they keep their provider tests as contract tests until one appears."
  - "Run the verification against the deployed Worker: it needs the real keys of the hosting platform and the network, and a contract test must run at commit."
applied_in:
  - "services/status/tests/contract/provider.node-test.mjs"
  - "architecture/runbooks/declaring-and-testing-boundaries.md"
recorded_by: copilot
---

The founder answered the question whether the other interfaces should get a Pact when a real caller exists with yes, and asked for Pact now for the real consumer that already exists. The wiring of outputs between infrastructure units, the other question of the same hand-back, was answered no for now.
