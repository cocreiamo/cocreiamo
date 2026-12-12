---
id: "2026-12-03-operating-model-18-organization-router-routing-rules-in-git-people"
scope: architecture
title: "Organization router: routing rules in git, people and channels in the secret store, reply endpoint (the reply path is OpenClaw's, not a separate endpoint: see the interface server)"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: coordinator
priority: normal
created: "2026-12-03"
satisfies:
  [
    theRouterDecidesRecipientAndChannelFromRecordedRules,
    theAddressesOfPeopleAndChannelsAreHeldOutsideEveryPublicRecord,
  ]
links:
  - "strategy/operating-model.md"
value: 5
time-criticality: 1
risk-reduction: 3
size: 8
---

# Organization router: routing rules in git, people and channels in the secret store, reply endpoint (the reply path is OpenClaw's, not a separate endpoint: see the interface server)

## Description

Gap 18 of the operating model approved by the founder on 2026-12-03 ([`strategy/operating-model.md`](../architecture/strategy/operating-model.md)); added after gaps 1 and 2, priority 18.

Organization router: routing rules in git, people and channels in the secret store, reply endpoint (the reply path is OpenClaw's, not a separate endpoint: see the interface server).

## Scope after the simplification of 2026-12-03

The organization router stays a stateless deterministic workflow; the 'organization coordinator' and 'team coordinators' are not agents: product management is the founder with the copilot. See [`2026-12-03-simplification-of-the-agent-system`](../architecture/decisions/2026-12-03-simplification-of-the-agent-system.md).

When: after the public monorepo exists ([decision](../architecture/decisions/2026-12-03-the-factory-and-the-assistant-wait-for-the-public-monorepo.md)).

## Log

- 2026-12-03, coordinator-copilot (sonnet) from architecture: simplification decided by the founder ([`2026-12-03-simplification-of-the-agent-system`](../architecture/decisions/2026-12-03-simplification-of-the-agent-system.md)): owner enabling to platform (enabling is an activity of the platform); scope updated.
- 2026-12-03, author / iso12207-gaps (opus): parked as `future` until the public monorepo exists, by the founder's decision 65 (the factory and the OpenClaw and router work wait); the record is kept as written.
- 2026-12-06, lane 4c (sonnet) from cocreiamo: the capability is written as the proposed requirements `theRouterDecidesRecipientAndChannelFromRecordedRules`, `theAddressesOfPeopleAndChannelsAreHeldOutsideEveryPublicRecord` in `shared/requirements/`, with the verification pending, so that it stays visible as not yet satisfied; the item stays `future`.
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (dropped, superseded), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. the router and its reply path are OpenClaw's (OpenClaw dropped entirely)
