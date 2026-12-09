---
id: "2026-12-05-the-pipeline-manages-its-own-edge-tokens"
date: "2026-12-05"
decided: "The permissions of the pipeline's two edge tokens are given by the apply pipeline, with the credential that changes tokens, as before 2026-12-04; the bootstrap no longer manages them. The personal site is confirmed in its new place and the old repositories mellow-river-www and rogita are archived by the copilot. The work is done in macro pull requests as it goes. The private monorepo requires the checks check and names."
words: "«si» to «Consiglio di farle gestire alla pipeline, come succedeva prima di stamattina.»; «fai tu» (confirm that the personal site works from its new place, then archive the repositories [mellow-river]-www and rogita); «fai tutto in macro pr al volo»"
supersedes: none
authorises: []
scope: ""
alternatives:
  - "Keep the tokens in the bootstrap: not chosen, the bootstrap runs with the founder's own sign-in and the only credential that can edit tokens is encrypted to the identity that applies, so the bootstrap cannot manage them."
  - "Give the founder a copy of the credential that changes tokens: not chosen, a second reader of the strongest credential has no gain over the job that already holds it."
applied_in:
  - "infrastructure/mise-tasks/pipeline/token-permissions"
  - "infrastructure/secrets/token-permissions"
  - ".github/workflows/apply.yml"
  - "infrastructure/source-control/rules.tf"
recorded_by: copilot
---

## Context

On 2026-12-04 the management of the two tokens moved from a task run by the apply pipeline into the bootstrap. The run of 2026-12-05 showed that the bootstrap cannot do it: its credential is the founder's sign-in, and the credential that changes tokens is not readable by it.

## Decision

The task `pipeline:token-permissions` is back in the apply job, before the apply, reading the single list `secrets/token-permissions`. It only adds a permission, reads the token back, and fails the run when a token lost anything. The resource, the inputs and the task of the bootstrap that managed the tokens are removed.

The founder also asked the copilot to confirm that the personal site works from its new place and then to archive the repositories mellow-river-www and rogita, and to work in macro pull requests. The same pull request requires `check` and `names` on the default branch of the private monorepo.

## Consequences

The next apply gives the plan token nothing it does not hold and removes nothing from either token. A permission a token lacks is a line in the list, merged by pull request.

In the founder's quoted words, the name of the personal site is replaced by its codename in square brackets (decision of 2026-12-09: the personal site is a tenant like the others).
