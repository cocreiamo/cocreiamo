---
id: "2026-12-03-operating-model-07-self-modification-gate"
scope: architecture
title: "Self-modification gate (agent configuration paths require the founder)"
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
value: 5
time-criticality: 2
risk-reduction: 13
size: 5
---

# Self-modification gate (agent configuration paths require the founder)

## Description

Gap 7 of the operating model approved by the founder on 2026-12-03 ([`strategy/operating-model.md`](../architecture/strategy/operating-model.md)); priority 7, in the order of that section.

Self-modification gate (agent configuration paths require the founder).

When: after the public monorepo exists ([decision](../architecture/decisions/2026-12-03-the-factory-and-the-assistant-wait-for-the-public-monorepo.md)).

## Log

- 2026-12-03, coordinator-copilot (sonnet) from architecture: simplification decided by the founder ([`2026-12-03-simplification-of-the-agent-system`](../architecture/decisions/2026-12-03-simplification-of-the-agent-system.md)): owner enabling to platform (enabling is an activity of the platform).
- 2026-12-03, author / iso12207-gaps (opus): parked as `future` until the public monorepo exists, by the founder's decision 65 (the factory and the OpenClaw and router work wait); the record is kept as written.
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (dropped, duplicate), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. same ask as 2026-12-03-require-code-owner-review-on-the-governance-paths (founder approval on agent configuration paths, ruleset still off in infrastructure/source-control/rules.tf)
