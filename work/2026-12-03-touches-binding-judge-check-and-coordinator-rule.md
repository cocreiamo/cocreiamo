---
id: "2026-12-03-touches-binding-judge-check-and-coordinator-rule"
scope: architecture
title: "`touches` binding: judge check and coordinator rule"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: coordinator
priority: high
created: "2026-12-03"
satisfies: none
satisfies-reason: "The requirement this item serves is not written yet; the reverse extraction (2026-12-03-reverse-extraction-of-implied-requirements) derives it."
links:
  - "strategy/operating-model.md"
value: 8
time-criticality: 5
risk-reduction: 8
size: 5
---

# `touches` binding: judge check and coordinator rule

## Description

Gap 4 of the operating model approved by the founder on 2026-12-03 ([`strategy/operating-model.md`](../architecture/strategy/operating-model.md)); priority 4, in the order of that section.

`touches` binding: judge check and coordinator rule.

## Scope after the simplification of 2026-12-03

The rule that no two work items with overlapping `touches` run in parallel is enforced by the deterministic dispatch workflow, not by a coordinator agent. See [`2026-12-03-simplification-of-the-agent-system`](../architecture/decisions/2026-12-03-simplification-of-the-agent-system.md).

## Log

- 2026-12-03, coordinator-copilot (sonnet) from architecture: simplification decided by the founder ([`2026-12-03-simplification-of-the-agent-system`](../architecture/decisions/2026-12-03-simplification-of-the-agent-system.md)): owner enabling to platform (enabling is an activity of the platform); scope updated.
- 2026-12-12T00:00Z backlog cut 1 by platform / lane backlog-cut-1 (sonnet) from cocreiamo: closed (dropped, superseded), founder's decision of 2026-12-12 («tutto resto si ok tutto come consigli»). superseded by the agent port of PR #178, which replaces apps, roles and the coordinator (founder 2026-12-12: «si agent port rende inutili»)
