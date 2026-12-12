---
id: "2026-12-03-event-orchestration-cancel-in-progress-per-record"
scope: architecture
title: "Event orchestration: cancel-in-progress per record; record-version binding; judge rejects stale deliveries"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: coordinator
priority: normal
created: "2026-12-03"
satisfies: none
satisfies-reason: "The requirement this item serves is not written yet; the reverse extraction (2026-12-03-reverse-extraction-of-implied-requirements) derives it."
links:
  - "strategy/operating-model.md"
value: 3
time-criticality: 1
risk-reduction: 5
size: 8
---

# Event orchestration: cancel-in-progress per record; record-version binding; judge rejects stale deliveries

## Description

Gap 16 of the operating model approved by the founder on 2026-12-03 ([`strategy/operating-model.md`](../architecture/strategy/operating-model.md)); added after gaps 1 and 2, priority 16.

Event orchestration: cancel-in-progress per record; record-version binding; judge rejects stale deliveries.

When: after the public monorepo exists ([decision](../architecture/decisions/2026-12-03-the-factory-and-the-assistant-wait-for-the-public-monorepo.md)).

## Log

- 2026-12-03, coordinator-copilot (sonnet) from architecture: simplification decided by the founder ([`2026-12-03-simplification-of-the-agent-system`](../architecture/decisions/2026-12-03-simplification-of-the-agent-system.md)): owner enabling to platform (enabling is an activity of the platform).
- 2026-12-03, author / iso12207-gaps (opus): parked as `future` until the public monorepo exists, by the founder's decision 65 (the factory and the OpenClaw and router work wait); the record is kept as written.
- 2026-12-12T00:00Z backlog cut 1 by platform / lane backlog-cut-1 (sonnet) from cocreiamo: closed (dropped, superseded), founder's decision of 2026-12-12 («tutto resto si ok tutto come consigli»). superseded by the agent port of PR #178, which replaces apps, roles and the coordinator (founder 2026-12-12: «si agent port rende inutili»)
