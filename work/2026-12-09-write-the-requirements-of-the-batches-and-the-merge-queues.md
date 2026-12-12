---
id: "2026-12-09-write-the-requirements-of-the-batches-and-the-merge-queues"
scope: .
title: "Write the requirements of the batches and of the merge queues, with their tests"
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
  - "infrastructure/source-control/"
value: 5
time-criticality: 8
risk-reduction: 5
size: 5
---

# Write the requirements of the batches and of the merge queues, with their tests

## Description

Phase 2 of `2026-12-09-the-reorganisation-runs-in-six-phases-in-large-batches`. One group, one pull request: the batch-size law (one pull request carries a whole control, not one item) and the queues that test several pull requests together, with a target batch of 4 on Trunk (private monorepo, set on 2026-12-09) and on GitHub's merge queue (public monorepo; its change is `work/2026-12-09-set-the-target-batch-of-the-public-merge-queue-to-4.md`). Requirements and tests: a pull request that carries one item of a control is flagged; the queue setting equals the target.

Acceptance: each requirement has a test seen to fail and then to pass.

## Log

- 2026-12-09T00:00Z opened by platform / copilot (sonnet)
- 2026-12-12T00:00Z backlog cut 1 by platform / lane backlog-cut-1 (sonnet) from cocreiamo: closed (dropped, superseded), founder's decision of 2026-12-12 («tutto resto si ok tutto come consigli»). superseded by the agent port of PR #178 (founder 2026-12-12)
