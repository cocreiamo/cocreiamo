---
id: "2026-12-03-operating-model-23-router-in-actions-delivering-to-openclaw"
scope: architecture
title: "Router in Actions delivering to OpenClaw"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: coordinator
priority: normal
created: "2026-12-03"
satisfies:
  [
    theRouterDeliversEachMessageWithItsReplyOptionsByAFixedProcedure,
    messageDeliveryAndReplyCollectionOpenNoInboundConnection,
  ]
links:
  - "strategy/operating-model.md"
value: 5
time-criticality: 1
risk-reduction: 2
size: 5
---

# Router in Actions delivering to OpenClaw

## Description

Gap 23 of the operating model approved by the founder on 2026-12-03 ([`strategy/operating-model.md`](../architecture/strategy/operating-model.md)); added after gaps 1 and 2, priority 23.

Router in Actions delivering to OpenClaw.

The router does not deliver through OpenClaw: it sends the message with buttons directly through the Telegram bot API from Actions (deterministic, no model, no inbound port). OpenClaw reads the bot's updates (replies and button callbacks) by long polling and turns them into record changes and `repository_dispatch`. OpenClaw hooks (`/hooks/agent` runs a model turn) stay disabled and no inbound tunnel is needed. See the interface server section of [`strategy/operating-model.md`](../architecture/strategy/operating-model.md).

When: after the public monorepo exists ([decision](../architecture/decisions/2026-12-03-the-factory-and-the-assistant-wait-for-the-public-monorepo.md)).

## Log

- 2026-12-03, coordinator-copilot (opus) from architecture: description updated after reading OpenClaw's primary sources (corrections in the operating model); the router no longer delivers to OpenClaw.
- 2026-12-03, coordinator-copilot (sonnet) from architecture: simplification decided by the founder ([`2026-12-03-simplification-of-the-agent-system`](../architecture/decisions/2026-12-03-simplification-of-the-agent-system.md)): owner enabling to platform (enabling is an activity of the platform).
- 2026-12-03, author / iso12207-gaps (opus): parked as `future` until the public monorepo exists, by the founder's decision 65 (the factory and the OpenClaw and router work wait); the record is kept as written.
- 2026-12-06, lane 4c (sonnet) from cocreiamo: the capability is written as the proposed requirements `theRouterDeliversEachMessageWithItsReplyOptionsByAFixedProcedure`, `messageDeliveryAndReplyCollectionOpenNoInboundConnection` in `shared/requirements/`, with the verification pending, so that it stays visible as not yet satisfied; the item stays `future`.
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (dropped, superseded), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. router to Telegram and OpenClaw long polling; OpenClaw dropped
