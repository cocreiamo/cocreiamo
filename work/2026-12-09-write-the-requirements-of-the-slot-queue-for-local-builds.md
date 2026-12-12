---
id: "2026-12-09-write-the-requirements-of-the-slot-queue-for-local-builds"
scope: .
title: "Write the requirements of the slot queue for local Bazel builds, with their tests"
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
value: 5
time-criticality: 5
risk-reduction: 5
size: 5
---

# Write the requirements of the slot queue for local Bazel builds, with their tests

## Description

Phase 2 of `2026-12-09-the-reorganisation-runs-in-six-phases-in-large-batches`. One group, one pull request: the requirements and tests for a slot queue that lets at most 2 local Bazel builds run at a time on the founder's machine (16 threads, 14 GB of memory), where the others wait their turn and none is dropped. Requirements follow `shared/skills/specifying-requirements/SKILL.md`: concern, use case with a misuse (an agent that starts a third build), the what-happens-if review (a build that crashes holding a slot, a slot taken twice at once).

Acceptance: each requirement has a test seen to fail and then to pass (with its `_detects_violation` companion); a third build waits; a slot of a crashed build is released.

## Log

- 2026-12-09T00:00Z opened by platform / copilot (sonnet)
- 2026-12-12T00:00Z backlog cut 1 by platform / lane backlog-cut-1 (sonnet) from cocreiamo: closed (dropped, superseded), founder's decision of 2026-12-12 («tutto resto si ok tutto come consigli»). superseded by the agent port of PR #178 (founder 2026-12-12)
