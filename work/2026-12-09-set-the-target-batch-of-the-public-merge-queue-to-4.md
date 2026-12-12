---
id: "2026-12-09-set-the-target-batch-of-the-public-merge-queue-to-4"
scope: .
title: "Set the target batch of the public monorepo's merge queue to 4 in the infrastructure code"
type: work-item
state: open
owner: platform
author: "platform / copilot (sonnet)"
priority: normal
created: "2026-12-09"
satisfies: none
satisfies-reason: "a change of infrastructure that serves the batch requirements of `work/2026-12-09-write-the-requirements-of-the-batches-and-the-merge-queues.md`, which does not exist as a requirement yet"
outcome: change
links:
  [
    "architecture/decisions/2026-12-09-the-reorganisation-runs-in-six-phases-in-large-batches.md",
  ]
touches:
  - "infrastructure/source-control/rules.tf"
  - "infrastructure/source-control/tests/source-control.tftest.hcl"
value: 3
time-criticality: 5
risk-reduction: 2
size: 1
---

# Set the target batch of the public monorepo's merge queue to 4 in the infrastructure code

## Description

Phase 2 of `2026-12-09-the-reorganisation-runs-in-six-phases-in-large-batches`. In `infrastructure/source-control/rules.tf` the merge queue has `max_entries_to_build = 5`, `max_entries_to_merge = 5` and `min_entries_to_merge = 1`. The target batch decided on 2026-12-09 is 4 (as on Trunk for the private monorepo): read the vendor's documentation for which setting is the batch (probably `max_entries_to_merge` and `min_entries_to_merge`), change it, update `tests/source-control.tftest.hcl`. The pipeline applies; never apply from a session.

Acceptance: the plan shows only the queue setting changed, the test over the setting passes after failing with the old value, and the pipeline applied it.

## Log

- 2026-12-09T00:00Z opened by platform / copilot (sonnet)
