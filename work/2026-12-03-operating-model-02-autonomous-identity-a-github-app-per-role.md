---
id: "2026-12-03-operating-model-02-autonomous-identity-a-github-app-per-role"
scope: architecture
title: "Autonomous identity: a GitHub App per role with least privilege, installed per repository (platform); the founder installs credentials"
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
value: 8
time-criticality: 2
risk-reduction: 13
size: 8
---

# Autonomous identity: a GitHub App per role with least privilege, installed per repository (platform); the founder installs credentials

## Description

Gap 2 of the operating model approved by the founder on 2026-12-03 ([`strategy/operating-model.md`](../architecture/strategy/operating-model.md)); priority 2, in the order of that section.

Autonomous identity: a GitHub App per role with least privilege, installed per repository (platform); the founder installs credentials.

## Scope after the simplification of 2026-12-03

Two autonomous Apps, author and reviewer, each with least privilege and installed per repository; plus the OpenClaw App (gap 22). There is no coordinator App: coordination is a deterministic workflow. The founder installs the credentials. See [`2026-12-03-simplification-of-the-agent-system`](../architecture/decisions/2026-12-03-simplification-of-the-agent-system.md).

When: after the public monorepo exists ([decision](../architecture/decisions/2026-12-03-the-factory-and-the-assistant-wait-for-the-public-monorepo.md)).

## Log

- 2026-12-03, coordinator-copilot (sonnet) from architecture: simplification decided by the founder ([`2026-12-03-simplification-of-the-agent-system`](../architecture/decisions/2026-12-03-simplification-of-the-agent-system.md)): scope updated.
- 2026-12-03, author / iso12207-gaps (opus): parked as `future` until the public monorepo exists, by the founder's decision 65 (the factory and the OpenClaw and router work wait); the record is kept as written.
- 2026-12-12T00:00Z backlog cut 1 by platform / lane backlog-cut-1 (sonnet) from cocreiamo: closed (dropped, superseded), founder's decision of 2026-12-12 («tutto resto si ok tutto come consigli»). superseded by the agent port of PR #178, which replaces apps, roles and the coordinator (founder 2026-12-12: «si agent port rende inutili»)
