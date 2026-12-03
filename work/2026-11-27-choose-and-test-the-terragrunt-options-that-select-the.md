---
id: "2026-11-27-choose-and-test-the-terragrunt-options-that-select-the"
scope: infrastructure
title: "Choose and test the Terragrunt options that select the affected units"
type: decision-request
state: done
owner: platform
author: coordinator-export (sonnet) from infrastructure
created: "2026-11-27"
closed: "2026-11-27"
origin: GitHub issue cocreiamo/infrastructure#4
labels: []
---

# Choose and test the Terragrunt options that select the affected units

## Issue body (2026-11-27, founder)

ADR 0007: Terragrunt works out which units a change affects. Choose the options against the pinned version and test them when the first workflow that plans is written. Decide also how long plan artifacts are kept.

## Comments

### 2026-11-27, founder

Verified on 2026-11-27 in Terragrunt's reference for `run`: `run --all --filter-affected -- plan` compares the branch with the default branch (like `--filter '[main...HEAD]'`), needs the whole history checked out, and destroys a removed unit only with `--filter-allow-destroy`. Plan artifacts are kept 7 days. Recorded in ADR-0007; to be tested with the first workflow that plans.

Closed on 2026-11-27 (done).
