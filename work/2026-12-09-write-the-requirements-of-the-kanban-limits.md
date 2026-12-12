---
id: "2026-12-09-write-the-requirements-of-the-kanban-limits"
scope: .
title: "Write the requirements of the kanban limits, with their tests"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: "platform / copilot (sonnet)"
priority: normal
created: "2026-12-09"
satisfies: none
satisfies-reason: "phase 2 of the reorganisation: the requirement of this group is written here, so none exists yet to be named; the record's closing adds the names"
outcome: change
links:
  [
    "architecture/decisions/2026-12-09-the-reorganisation-runs-in-six-phases-in-large-batches.md",
  ]
touches:
  - "shared/"
  - "work/"
value: 5
time-criticality: 8
risk-reduction: 5
size: 5
---

# Write the requirements of the kanban limits, with their tests

## Description

Phase 2 of `2026-12-09-the-reorganisation-runs-in-six-phases-in-large-batches`. One group, one pull request: at most 3 controls in implementation at a time; a new one starts only when one is finished; finished means the requirement is written, its test was seen to fail and then to pass, the implementation is merged and the weekly readiness report shows the linked items met. Requirements and tests: a fourth control cannot enter implementation; a control is not closed while one of the four conditions fails.

Acceptance: each requirement has a test seen to fail and then to pass.

## Log

- 2026-12-09T00:00Z opened by platform / copilot (sonnet)
- 2026-12-12T00:00Z backlog cut 1 by platform / lane backlog-cut-1 (sonnet) from cocreiamo: closed (dropped, superseded), founder's decision of 2026-12-12 («tutto resto si ok tutto come consigli»). the founder chose real capacity, not WIP limits
