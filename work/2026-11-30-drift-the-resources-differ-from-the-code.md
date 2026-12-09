---
id: "2026-11-30-drift-the-resources-differ-from-the-code"
scope: infrastructure
title: "Drift: the resources differ from the code"
type: incident
state: done
owner: platform
author: coordinator-export (sonnet) from infrastructure
created: "2026-11-30"
closed: "2026-11-30"
origin: GitHub issue cocreiamo/infrastructure#104
labels: ["drift"]
---

# Drift: the resources differ from the code

## Issue body (2026-11-30, agent)

### Plan

**build-cache**: 10 to create

- `cloudflare_account_token.deploy`: create
- `cloudflare_account_token.parent`: create
- `cloudflare_r2_bucket.cache`: create
- `cloudflare_r2_bucket_lifecycle.cache`: create
- `cloudflare_r2_custom_domain.cache`: create
- `github_actions_secret.worker["CLOUDFLARE_ACCOUNT_ID"]`: create
- `github_actions_secret.worker["CLOUDFLARE_API_TOKEN"]`: create
- `github_actions_secret.worker["R2_ACCOUNT_ID"]`: create
- `github_actions_secret.worker["R2_PARENT_ACCESS_KEY_ID"]`: create
- `github_actions_secret.worker["R2_PARENT_SECRET_ACCESS_KEY"]`: create

**dns**: no change

**edge**: no change

**email**: no change

**organization**: no change

**sites**: no change

**source-control**: no change

**tenants/nimble-harbor**: no change

**tenants/silver-falcon**: no change

Addresses and actions only. The detail is in the encrypted artifact of the run: `mise run plan:show -- <run id>`.

Run: github.com/cocreiamo/infrastructure/actions/runs/46451101560 (repository deleted; its history is in the private archive)

## Comments

### 2026-11-30, founder

The difference was in the rules of age of the bucket of the build cache: the first form of the code left out what the platform returns for every rule, which showed as a change at every plan. Corrected and applied (pull request 105); a plan of every unit made afterwards shows no change in that unit.

Closed on 2026-11-30 (done).

- 2026-12-06, author / close-the-12207-profile (opus): no postmortem needed: a drift of one rule set, corrected and verified by a clean plan, no data lost.
