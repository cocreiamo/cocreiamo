---
id: "2026-12-03-operating-model-24-approval-links-for-one-way-doors-in"
scope: architecture
title: "Approval links for one-way doors in notifications"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: coordinator
priority: normal
created: "2026-12-03"
satisfies: [aNotificationOfAOneWayDoorCarriesAnApprovalLinkForThatDoorAlone]
links:
  - "strategy/operating-model.md"
value: 3
time-criticality: 1
risk-reduction: 3
size: 5
---

# Approval links for one-way doors in notifications

## Description

Gap 24 of the operating model approved by the founder on 2026-12-03 ([`strategy/operating-model.md`](../architecture/strategy/operating-model.md)); added after gaps 1 and 2, priority 24.

Approval links for one-way doors in notifications.

When: after the public monorepo exists ([decision](../architecture/decisions/2026-12-03-the-factory-and-the-assistant-wait-for-the-public-monorepo.md)).

## Log

- 2026-12-03, coordinator-copilot (sonnet) from architecture: simplification decided by the founder ([`2026-12-03-simplification-of-the-agent-system`](../architecture/decisions/2026-12-03-simplification-of-the-agent-system.md)): owner enabling to platform (enabling is an activity of the platform).
- 2026-12-03, author / iso12207-gaps (opus): parked as `future` until the public monorepo exists, by the founder's decision 65 (the factory and the OpenClaw and router work wait); the record is kept as written.
- 2026-12-06, lane 4c (sonnet) from cocreiamo: the capability is written as the proposed requirement `aNotificationOfAOneWayDoorCarriesAnApprovalLinkForThatDoorAlone` in `shared/requirements/`, with the verification pending, so that it stays visible as not yet satisfied; the item stays `future`.
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (dropped, superseded), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. rides on the router and the assistant's Telegram notifications, which no longer exist; the founder decides in chat
