---
id: "2026-12-03-shared-reusable-workflows-for-coordinator-writer-reviewer"
scope: architecture
title: "Shared reusable workflows for coordinator, writer, reviewer in .github, from anima's design (event-driven, concurrency, timeout, kill switch, egress firewall, transcript artifact)"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: coordinator
priority: high
created: "2026-12-03"
satisfies: [twoAutonomousIdentities]
links:
  - "strategy/operating-model.md"
value: 13
time-criticality: 2
risk-reduction: 8
size: 13
---

# Shared reusable workflows for coordinator, writer, reviewer in .github, from anima's design (event-driven, concurrency, timeout, kill switch, egress firewall, transcript artifact)

## Description

Gap 3 of the operating model approved by the founder on 2026-12-03 ([`strategy/operating-model.md`](../architecture/strategy/operating-model.md)); priority 3, in the order of that section.

Shared reusable workflows for coordinator, writer, reviewer in .github, from anima's design (event-driven, concurrency, timeout, kill switch, egress firewall, transcript artifact).

## Scope after the simplification of 2026-12-03

The shared reusable workflows are: the event that dispatches an author job, the author job, the reviewer job, the merge path. There is no coordinator agent: dispatch is deterministic workflow. Roles are author and reviewer only. See [`2026-12-03-simplification-of-the-agent-system`](../architecture/decisions/2026-12-03-simplification-of-the-agent-system.md).

When: after the public monorepo exists ([decision](../architecture/decisions/2026-12-03-the-factory-and-the-assistant-wait-for-the-public-monorepo.md)).

## Log

- 2026-12-03, coordinator-copilot (sonnet) from architecture: simplification decided by the founder ([`2026-12-03-simplification-of-the-agent-system`](../architecture/decisions/2026-12-03-simplification-of-the-agent-system.md)): owner enabling to platform (enabling is an activity of the platform); scope updated.
- 2026-12-03, author / iso12207-gaps (opus): parked as `future` until the public monorepo exists, by the founder's decision 65 (the factory and the OpenClaw and router work wait); the record is kept as written.
- 2026-12-12T00:00Z backlog cut 1 by platform / lane backlog-cut-1 (sonnet) from cocreiamo: closed (dropped, superseded), founder's decision of 2026-12-12 («tutto resto si ok tutto come consigli»). superseded by the agent port of PR #178, which replaces apps, roles and the coordinator (founder 2026-12-12: «si agent port rende inutili»)
