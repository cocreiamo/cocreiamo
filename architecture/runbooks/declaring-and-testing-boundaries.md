# Declaring and testing a component's boundaries

The golden path for a new component, or a new interface of an existing one. The decision is `decisions/2026-12-04-every-boundary-between-components-is-declared-and-has-a-contract-test.md`; the rule that points here is rule 7 of `shared/skills/releasing-a-component/SKILL.md`.

A boundary is anything one component takes from another: an HTTP call, a binding to a resource a unit creates, a value one unit reads from another, a file one folder reads from another. Each is declared in a map and has a test run by the side that provides it.

## 1. Declare the component and its interfaces

Put a `catalog-info.yaml` in the folder of the component, in the Backstage descriptor format (`services/status/catalog-info.yaml` is the model to copy):

- A `Component` with `providesApis`, `consumesApis` and `dependsOn`.
- An `API` entity for each interface the component provides, with three annotations: `cocreiamo.com/contract-test` (the file of the provider's test), `cocreiamo.com/contract-command` (the command that runs it, from the folder of the provider) and, when the contract is a file, `cocreiamo.com/contract`.
- A component that consumes an interface names the tests of its side in `cocreiamo.com/consumer-test`.

`mise run interfaces:check` fails on a component without a descriptor, a consumer of an interface nobody provides, a `dependsOn` that names no component, an interface without a contract test that exists, and a consumed interface without a command. It discovers the components from `[monorepo]` in the root `mise.toml`.

## 2. Test the boundary on both sides

| Boundary                                       | Declare it in                                                             | Test it with                                                                                                                                                                                                               |
| ---------------------------------------------- | ------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| An HTTP interface between our own components   | a Pact written by the consumer, kept in the consumer's folder             | the consumer test writes the Pact (`services/sites/tests/contract/`); the provider verifies it with the official Pact verifier against the Worker served locally (`services/status/tests/contract/provider.node-test.mjs`) |
| A Worker's bindings, variables and secrets     | `wrangler.jsonc`, validated by `shared/schemas/worker-config.schema.json` | `tests/bindings.test.js` of the Worker, which calls `bindingTests` of `services/bindings-test.js` in the Workers runtime                                                                                                   |
| A value one Terragrunt unit takes from another | a `dependency` block in its `terragrunt.hcl`                              | `infrastructure/tests/repository/test_dependencies.py` (platform units and cells); a cell declares none, it reads the platform contract (ADR-0022); `mise run dag:show` prints the graph                                                                                                                               |
| A condition a resource needs of another        | `precondition`, `postcondition` or `check` in the module                  | a `tofu test` with `mock_provider` in the `tests/` of the unit or of `modules/cell`                                                                                                                                        |
| A configuration file that is not code          | a schema in `shared/schemas/` and a line of `map.toml`                    | `mise run schemas:check`                                                                                                                                                                                                   |

Rules that apply to every row:

1. The provider runs the test of the interface; the consumer owns the contract file. A change to the contract that narrows what the provider promises is a decision (`releasing-a-component`, rule 7).
2. A binding is declared in `wrangler.jsonc` and named in the code once; renaming it on one side breaks the test of the other.
3. A dependency block uses `skip_outputs = true` while the values still come from the encrypted inputs of the other unit; moving to its outputs changes where an applied value comes from, so it needs a real plan that shows no difference.
4. Never decrypt a `*.enc.yaml` to write a schema or a test; a schema describes the keys, which are in clear.

An interface gets a Pact contract as soon as it has a real consumer of ours (decision of 2026-12-04, `decisions/2026-12-04-an-interface-gets-a-pact-contract-as-soon-as-it-has-a-real-consumer.md`). The token the provider checks is never weakened for the test: the verification makes a key pair, gives the local entry its public part and signs the token the Worker receives.

## 3. Add the check to the folder's checks

A new kind of boundary check is a requirement in the folder's SysML model, a test named as its verification with its `_detects_violation` companion, and a line in the package's `BUILD.bazel` (`shared/skills/writing-fitness-functions/SKILL.md`). The cross-folder run, `mise run interfaces:test`, runs the `contract-command` of every interface that has a consumer; a scheduled workflow calls it.

## 4. Before the pull request

- `mise run interfaces:check` and `mise run schemas:check` pass.
- The tests of the folders touched pass; the provider test is red when the consumer's contract is made incompatible (try it once).
- `mise run dag:show` shows the edge of a new dependency.
