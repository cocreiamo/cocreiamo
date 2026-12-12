---
id: "2026-12-03-monorepo-infrastructure-unit-names-and-state"
scope: architecture
title: "Monorepo: names for the infrastructure units that do not collide with services"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: copilot / monorepo-whole (opus)
priority: normal
created: "2026-12-03"
satisfies: none
satisfies-reason: "The requirement is the one-monorepo target; no requirement names the unit names."
links:
  - "decisions/2026-12-03-the-target-is-one-public-monorepo-and-one-private-monorepo.md"
touches:
  - "infrastructure/build-cache/"
  - "infrastructure/sites/"
  - "infrastructure/status/"
value: 2
time-criticality: 2
risk-reduction: 2
size: 3
---

# Monorepo: names for the infrastructure units that do not collide with services

## Description

The units `infrastructure/build-cache`, `infrastructure/sites` and `infrastructure/status` have the names of the folders `services/build-cache`, `services/sites` and `services/status`. They are not renamed in the import: the state path of a unit is its path relative to `root.hcl` (`prefix = path_relative_to_include()`), so a rename moves the state of the unit and needs a state move in the bucket, which is a founder-approved step of the pipeline, never part of an import.

Proposal: the units become `infrastructure/workers/build-cache`, `infrastructure/workers/sites` and `infrastructure/workers/status` (the Cloudflare side of each service: the token, the bucket, the secrets it writes), so that `infrastructure/<x>` never reads as `services/<x>`. The move is, per unit: a `moved`-free state copy (`tofu state mv` is not possible across prefixes; copy the object of the state in the bucket to the new prefix, plan to prove no change, then delete the old object after the founder approves), one unit per pull request, after the pipeline has switched to the monorepo (the round that enables `apply.yml`). Until then the names stay, and `architecture.toml` and the generated map name each unit with its `unit:` node.

Acceptance: a plan of each renamed unit reports no change; the old state objects are deleted with the founder's approval.

## Log

- 2026-12-03, copilot / monorepo-whole (opus): opened with the pull request that makes the tree whole; the founder's list says not to rename these units in the first pass.
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: the infrastructure and pipeline decisions behind it changed or its subject is gone), founder's approval of 2026-12-12 («si per tutto come consigli»).
