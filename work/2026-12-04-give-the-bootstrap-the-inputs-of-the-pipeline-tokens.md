---
type: work-item
state: open
owner: platform
assignee:
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-04"
closed:
priority: high
scope: infrastructure
satisfies: none
satisfies-reason: "the bootstrap cannot be planned since the token permissions and merge settings moved into it; until it is applied the audit-log permission the founder approved is not live"
outcome: change
links:
  [
    "architecture/decisions/2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell.md",
    "architecture/decisions/2026-12-04-the-read-only-edge-token-reads-the-audit-log.md",
  ]
touches: ["infrastructure/bootstrap/**"]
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
