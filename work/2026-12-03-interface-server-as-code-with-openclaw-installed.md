---
id: "2026-12-03-interface-server-as-code-with-openclaw-installed"
scope: architecture
title: "Assistant service always available (gateway as a service, supported runtime)"
type: work-item
state: dropped
closed: "2026-12-12"
owner: founder
author: coordinator
priority: normal
created: "2026-12-03"
satisfies:
  [
    thePersonalAssistantIsReachableForAMinimumShareOfEachMonth,
    theRuntimeOfThePersonalAssistantIsOneThatItsSupplierSupports,
  ]
links:
  - "strategy/operating-model.md"
value: 5
time-criticality: 1
risk-reduction: 2
size: 8
---

# Assistant service always available (gateway as a service, supported runtime)

## Description

Gap 21 of the operating model approved by the founder on 2026-12-03 ([`strategy/operating-model.md`](../architecture/strategy/operating-model.md)); added after gaps 1 and 2, priority 21.

The founder's personal assistant must always be available: the OpenClaw gateway runs as a service on the founder's own machine and its runtime is kept at the version the project supports. This is a service requirement, not a security one.

The founder on the boundary, 2026-12-03: «vorrei che tools-deny no … la sicurezza non deve essere a edge secondo me … è un MIO ASSISTENTE»; «non dobbiamo rendere ht-bare bullet proof». The host configuration (tools, user, disk, network) is the founder's choice. The only hard rule is that the host never holds organization credentials with administrator power (see the interface server section of [`strategy/operating-model.md`](../architecture/strategy/operating-model.md)). Updates: pinned version and a deliberate weekly update after reading the advisories, never automatic.

When: after the public monorepo exists ([decision](../architecture/decisions/2026-12-03-the-factory-and-the-assistant-wait-for-the-public-monorepo.md)).

## Log

- 2026-12-03, coordinator-copilot (opus) from architecture: description updated after reading OpenClaw's primary sources (corrections in the operating model).
- 2026-12-03, coordinator-copilot (opus) from architecture: rewritten after the founder's decision on the assistant boundary; the hardened-server recipe is removed; owner changed from platform to founder.
- 2026-12-03, coordinator-copilot (sonnet) from architecture: simplification decided by the founder ([`2026-12-03-simplification-of-the-agent-system`](../architecture/decisions/2026-12-03-simplification-of-the-agent-system.md)): checked, no change.
- 2026-12-03, author / iso12207-gaps (opus): parked as `future` until the public monorepo exists, by the founder's decision 65 (the factory and the OpenClaw and router work wait); the record is kept as written.
- 2026-12-06, lane 4c (sonnet) from cocreiamo: the capability is written as the proposed requirements `thePersonalAssistantIsReachableForAMinimumShareOfEachMonth`, `theRuntimeOfThePersonalAssistantIsOneThatItsSupplierSupports` in `shared/requirements/`, with the verification pending, so that it stays visible as not yet satisfied; the item stays `future`.
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (dropped, superseded), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. OpenClaw dropped entirely (gateway as a service for the personal assistant)
