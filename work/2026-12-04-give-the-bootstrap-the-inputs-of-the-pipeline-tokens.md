---
type: work-item
state: done
owner: platform
assignee:
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-04"
closed: "2026-12-05"
priority: high
scope: infrastructure
satisfies: none
satisfies-reason: "the bootstrap cannot be planned since the token permissions and merge settings moved into it; until it is applied the audit-log permission the founder approved is not live"
outcome: change
links:
  [
    "architecture/decisions/2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell.md",
    "2026-12-04-the-read-only-edge-token-reads-the-audit-log (in the private knowledge base)",
  ]
touches:
  [
    "infrastructure/bootstrap/**",
    "infrastructure/secrets/token-permissions",
    "infrastructure/mise-tasks/pipeline/update-token-permissions",
  ]
---

# Give the bootstrap the inputs of the pipeline tokens

## Description

Since the pipeline's edge tokens and the merge settings became resources of `infrastructure/bootstrap` (pull request #38), `mise run bootstrap -- plan` stops on two required variables that `bootstrap/inputs.enc.yaml` does not hold: `cloudflare_account_id` and `pipeline_token_ids` (the identifiers of the plan and apply tokens, which are adopted). A third input matters more: `pipeline_token_other_policies` defaults to empty, and an update replaces the whole token, so an apply with the default would strip every zone and bucket permission the two tokens hold today and stop the pipeline.

To do, before any apply of the bootstrap:

1. A task that reads, with the maintainer's own sign-in to the edge platform, the policies each of the two tokens holds today and writes into `bootstrap/inputs.enc.yaml` (encrypted, never printed) the account, the two identifiers and the policies that `cloudflare-tokens.tf` does not declare. Only counts and names are printed.
2. A test of `cloudflare-tokens.tf` that a token's declared policies plus `pipeline_token_other_policies` equal what the platform answered, so the first plan shows the tokens unchanged except the audit-log permission.
3. The plan read: only the added permission on the plan token and the adoption of the merge settings; anything removed from a token goes back to the founder.

## Log

- 2026-12-04T23:10Z opened by copilot / parent-session (opus): the plan run from the founder's machine stopped on the two missing variables; nothing was applied.
- 2026-12-05 parent-session (opus) via subagent: the task `tokens:generate-inputs` (`infrastructure/mise-tasks/tokens/generate-inputs`) reads both tokens with the token that only reads (`Account API Tokens Read`), signed in as the maintainer, and writes the account, the two identifiers, the policies the code does not declare and everything each token holds into `bootstrap/inputs.enc.yaml`; it prints counts and names. The permissions the code declares moved to `bootstrap/pipeline-permissions.json`, which the task and the unit both read. The guard is a precondition on `cloudflare_account_token.pipeline` against `pipeline_token_held`: the plan stops when a token would lose a permission or its resources; tested in `bootstrap.tftest.hcl` and the task in `tests/repository/test_token_inputs.py`, with stand-ins only. What the guard cannot prove without a real read: that the platform's answer has the shape the stand-ins record, and that a condition, an expiry or a start date of a token (which the code does not set) is kept; the task names a token that has one and the plan is read for it. Item 3, the read of the first plan, stays with the founder: the work item is not closed until they have run the task and the plan.
- 2026-12-05T00:55Z progress by copilot / parent-session (opus), run from the founder's machine with their sign-in at their word («esegui tu comando poi»): the task first found no token, because the code named the two tokens by invented names; the platform's names are `infrastructure-plan` and `infrastructure-tofu`, now in the code. The task then wrote the inputs: nothing to add on either token, because the plan token already holds `Account Settings Read`, the permission the audit-log read needs. The bootstrap plan then stopped on three defects, so nothing was applied: (1) it imported the merge settings of the deleted repository `infrastructure` (removed from `repositories.json`); (2) the permission names were encoded twice (`urlencode` before the provider encodes; fixed); (3) the edge provider of the bootstrap has no credential that can read or change tokens: `CLOUDFLARE_BOOTSTRAP_TOKEN` is encrypted with the key of the apply identity, which a person's sign-in does not decrypt, so the tokens cannot be managed from the bootstrap as it stands. Open: decide where the tokens are managed (the bootstrap with a credential the founder holds, or a unit the apply runs as the deleted task did); until then the tokens stay as they are, and the audit-log permission is already held.
- 2026-12-05 closed by copilot / subagent (sonnet), at the founder's «si» (decision 2026-12-05-the-pipeline-manages-its-own-edge-tokens): the tokens are no longer managed by the bootstrap. The task `pipeline:update-token-permissions` and the list `secrets/token-permissions` are back, run by the apply job before it applies, with the credential that changes tokens; the list holds `Account Settings Read` on the plan token, which the platform already holds, so the next apply adds nothing and removes nothing. Removed from the bootstrap: `cloudflare-tokens.tf`, `pipeline-permissions.json`, the four token inputs (variables, imports, tests), the edge provider, the task `tokens:generate-inputs` and its test. Items 1 to 3 of the description are superseded: the pipeline's task adds only and fails a run when a token lost anything. The keys of the token inputs in `bootstrap/inputs.enc.yaml` are removed with `sops unset` (see the pull request).
