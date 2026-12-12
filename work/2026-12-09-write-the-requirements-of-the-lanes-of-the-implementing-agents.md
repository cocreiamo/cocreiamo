---
id: "2026-12-09-write-the-requirements-of-the-lanes-of-the-implementing-agents"
scope: .
title: "Write the requirements of the lanes of the implementing agents, with their tests"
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
value: 8
time-criticality: 8
risk-reduction: 8
size: 8
---

# Write the requirements of the lanes of the implementing agents, with their tests

## Description

Phase 2 of `2026-12-09-the-reorganisation-runs-in-six-phases-in-large-batches`. One group, one pull request: 3 implementing agents at a time, each owning a disjoint set of folders (a lane), and up to 40 agents that only read and write text. Requirements and tests: two lanes never share a folder, an agent writes only inside its lane, a fourth implementing agent is refused. The what-happens-if review covers a change that must cross two lanes.

Acceptance: each requirement has a test seen to fail and then to pass; a write outside the lane is detected.

## Log

- 2026-12-09T00:00Z opened by platform / copilot (sonnet)
- 2026-12-12T00:00Z backlog cut 1 by platform / lane backlog-cut-1 (sonnet) from cocreiamo: closed (dropped, superseded), founder's decision of 2026-12-12 («tutto resto si ok tutto come consigli»). the lane rules live in the session memory
