---
type: work-item
state: open
owner: founder
assignee:
author: platform / port-d (sonnet) from cocreiamo
created: "2026-12-11"
priority: high
scope: infrastructure
satisfies: none
satisfies-reason: "it lists what a person must give or run before the break-glass of the owners and the restore drill work in full; the requirements are in infrastructure/requirements/"
outcome: change
links:
  - "work/2026-12-09-every-automatic-block-of-the-infrastructure-needs-a-break-glass.md"
  - "work/2026-12-06-nightly-backup-of-the-organization-to-r2.md"
touches:
  - "infrastructure/bootstrap/break-glass.tf"
  - "infrastructure/bootstrap/restore-drill.tf"
  - "infrastructure/source-control/rules.tf"
  - "shared/facts/break-glass.cue"
  - "shared/facts/backups.cue"
value: 3
time-criticality: 2
risk-reduction: 3
size: 3
---

# The break-glass and the restore drill need a bootstrap apply and two follow-ups

## Description

The break-glass of the owners and the weekly restore drill are in code, and both switches are off. Each item below needs a person; none is done by the pull request that added them.

1. Apply the bootstrap (decision 2026-12-09-the-copilot-applies-the-units-kept-out-of-the-pipeline: the copilot runs it, the founder approves the commands). It creates the entitlement `repair-the-pipeline` of the access manager, the organization sink of its entries into the audit bucket, the read of one view of that bucket by the identity of the daily audit, the interface of the access manager, the service account of the restore drill, its read of the secret of the age identity, and its federation from the Environment of the drill on main. The sign-in that applies needs `roles/privilegedaccessmanager.admin` and `roles/iam.securityAdmin` on the organization (Google asks both to create an entitlement). Unverified: whether the service agent of the access manager needs a role before the first grant; whether the identity of the drill, which holds no `serviceUsageConsumer`, can call Secret Manager.
2. After the pipeline applies `source-control`, the identity that plans reads the bypass list of a ruleset as empty (GAP-009), so every plan of that unit shows a difference: add `lifecycle { ignore_changes = [bypass_actors] }` to `github_repository_ruleset.this` in a pull request merged right after that apply, not before.
3. Turn the switches on, each by a pull request: `breakGlass.audit` in `shared/facts/break-glass.cue` when item 1 is applied, and `backupIdentity.drill` in `shared/facts/backups.cue` when item 1 is applied and the pipeline has applied `backups` (the reading token and the Environment `restore-drill`). Unverified until the first run: whether the App that plans may read the audit log of the organization (the documentation names an owner's token), and whether a ruleset change by the pipeline appears as `cocreiamo-infrastructure[bot]`.

## Log

- 2026-12-11T18:00Z platform / port-d (sonnet) from cocreiamo: opened with the pull request that rewrites pull requests 106 and 108.
