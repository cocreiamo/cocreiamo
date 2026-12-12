---
id: "2026-12-03-operating-model-22-openclaw-s-minimal-identity"
scope: architecture
title: "OpenClaw's minimal identity (a GitHub App: write `work/` records, send `repository_dispatch`)"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: coordinator
priority: normal
created: "2026-12-03"
satisfies:
  [
    theAssistantIdentityCarriesOnlyPermissionsToProposeAndSignal,
    twoAutonomousIdentities,
  ]
links:
  - "strategy/operating-model.md"
value: 3
time-criticality: 1
risk-reduction: 5
size: 5
---

# OpenClaw's minimal identity (a GitHub App: write `work/` records, send `repository_dispatch`)

## Description

Gap 22 of the operating model approved by the founder on 2026-12-03 ([`strategy/operating-model.md`](../architecture/strategy/operating-model.md)); added after gaps 1 and 2, priority 22.

OpenClaw's minimal identity (a GitHub App: write `work/` records, send `repository_dispatch`).

OpenClaw's own tool is a small MCP server with two functions: write a `work/` record change through a branch and pull request, and send `repository_dispatch`. It holds the OpenClaw App key and is the only tool the gateway has; no ClawHub skills are installed (see the interface server section of [`strategy/operating-model.md`](../architecture/strategy/operating-model.md)).

When: after the public monorepo exists ([decision](../architecture/decisions/2026-12-03-the-factory-and-the-assistant-wait-for-the-public-monorepo.md)).

## Log

- 2026-12-03, coordinator-copilot (opus) from architecture: description updated after reading OpenClaw's primary sources (corrections in the operating model).
- 2026-12-03, coordinator-copilot (opus) from architecture: confirmed after the founder's decision on the assistant boundary: this App is the assistant's whole identity toward GitHub; the host holds no administrator credential (see the interface server section of the operating model).
- 2026-12-03, coordinator-copilot (sonnet) from architecture: simplification decided by the founder ([`2026-12-03-simplification-of-the-agent-system`](../architecture/decisions/2026-12-03-simplification-of-the-agent-system.md)): checked, no change.
- 2026-12-03, author / iso12207-gaps (opus): parked as `future` until the public monorepo exists, by the founder's decision 65 (the factory and the OpenClaw and router work wait); the record is kept as written.
- 2026-12-06, lane 4c (sonnet) from cocreiamo: the capability is written as the proposed requirement `theAssistantIdentityCarriesOnlyPermissionsToProposeAndSignal` in `shared/requirements/`, with the verification pending, so that it stays visible as not yet satisfied; the item stays `future`.
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (dropped, superseded), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. OpenClaw is dropped; infrastructure/apps/cocreiamo-ai-assistant.json is its App and is not installed
