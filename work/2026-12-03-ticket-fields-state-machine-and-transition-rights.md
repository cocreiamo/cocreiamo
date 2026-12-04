---
id: "2026-12-03-ticket-fields-state-machine-and-transition-rights"
scope: architecture
title: "Ticket fields, state machine and transition rights in the `work/` format; `Work:` trailer"
type: work-item
state: done
closed: "2026-12-04"
owner: platform
author: coordinator
priority: normal
created: "2026-12-03"
satisfies: [oneBacklogFormat]
links:
  - "strategy/operating-model.md"
---

# Ticket fields, state machine and transition rights in the `work/` format; `Work:` trailer

## Description

Gap 13 of the operating model approved by the founder on 2026-12-03 ([`strategy/operating-model.md`](../architecture/strategy/operating-model.md)); added after gaps 1 and 2, priority 13.

Ticket fields, state machine and transition rights in the `work/` format; `Work:` trailer.

## Scope after the simplification of 2026-12-03

Spike and adopter are fields of the work item (`outcome: record`; `target: <consumer repository>`), not roles. One backlog format, `work/`. See [`2026-12-03-simplification-of-the-agent-system`](../architecture/decisions/2026-12-03-simplification-of-the-agent-system.md).

## Log

- 2026-12-03, coordinator-copilot (sonnet) from architecture: simplification decided by the founder ([`2026-12-03-simplification-of-the-agent-system`](../architecture/decisions/2026-12-03-simplification-of-the-agent-system.md)): owner enabling to platform (enabling is an activity of the platform); scope updated.
- 2026-12-04T12:00Z done by copilot / parent-session (opus): Fields, outcome/target, Work trailer exist
- 2026-12-04T06:30Z done by copilot / parent-session (opus) in the backlog triage: the fields, outcome, target and the Work trailer exist and work:check and work:trailers enforce them
