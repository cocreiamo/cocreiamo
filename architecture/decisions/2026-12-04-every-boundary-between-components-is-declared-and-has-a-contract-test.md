---
id: "2026-12-04-every-boundary-between-components-is-declared-and-has-a-contract-test"
date: "2026-12-04"
decided: "Every boundary between components is declared in a map and has a contract test. The map is one catalog-info.yaml per component in the Backstage descriptor format (providesApis, consumesApis, dependsOn, and an API entity with its contract test); a check fails on a missing descriptor, an undeclared provider or an interface without a contract test, and a scheduled run executes each provider's contract tests against its consumers. The tools that make the boundaries checkable are adopted now, each with a real use: explicit dependency blocks between Terragrunt units and a task that prints the graph; preconditions, postconditions and check blocks of OpenTofu at the boundaries of the units; tofu test with mock_provider; the tflint rulesets of AWS and Google (none is maintained for Cloudflare); JSON Schema for the configuration files that are not code, validated by check-jsonschema; a binding test per Worker in the Workers runtime; and Pact for the one HTTP boundary between our own components, the configuration of a status page sent by the shared site workflow to the status Worker, with the contract kept as a file in the repository and no broker."
words: "si per tutto ... adotta tutto ... oggi non servono, trovo il modo di utilizzarli, cioè li perderemmo se non li adottiamo adesso. È l'opportunità perfetta di adottarli adesso e tracciare il golden path."
supersedes: none
authorises: []
scope: "the monorepo cocreiamo/cocreiamo"
class: "none: no standing authorisation is granted"
end: "until revoked"
alternatives:
  - "Adopt each tool when a need appears: cheaper today, but each would be adopted later without the one real use that shows how, and the golden path would not exist when the next component needs it."
  - "Run the Pact verifier against a started Worker: it needs an address and a token that only the tests of the Worker can sign, so the provider verification replays the contract in the Workers runtime instead."
  - "Read the values of a unit from the outputs of the unit it depends on: it changes where the applied values come from and needs a real plan; the dependency blocks keep the values as they are and only write the graph."
applied_in:
  - "architecture/runbooks/declaring-and-testing-boundaries.md"
  - "shared/skills/releasing-a-component/SKILL.md"
  - "shared/requirements/every-boundary-between-components-is-declared-and-has-a-contract-test.sysml"
recorded_by: copilot
---

The founder answered «si per tutto» to "every boundary between components is declared in a map and has a contract test", and then asked to adopt all of the tools above at once. This record is the source of the requirements named in `applied_in` and of the golden path in `architecture/runbooks/declaring-and-testing-boundaries.md`.
