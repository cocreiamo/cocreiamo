---
id: "2026-12-03-migrate-anima-backlog-and-infrastructure-gaps-toml"
scope: architecture
title: "Migrate anima backlog and infrastructure gaps.toml to `work/`"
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

# Migrate anima backlog and infrastructure gaps.toml to `work/`

## Description

Gap 14 of the operating model approved by the founder on 2026-12-03 ([`strategy/operating-model.md`](../architecture/strategy/operating-model.md)); added after gaps 1 and 2, priority 14.

Migrate anima backlog and infrastructure gaps.toml to `work/`.

The infrastructure part (the gaps.toml of infrastructure and the repository settings) is the platform's; the anima backlog part is the product team's, on the same format.

## Scope after the simplification of 2026-12-03

The migration is to the one backlog format, `work/`, for every repository. See [`2026-12-03-simplification-of-the-agent-system`](../architecture/decisions/2026-12-03-simplification-of-the-agent-system.md).

## Log

- 2026-12-03, coordinator-copilot (sonnet) from architecture: simplification decided by the founder ([`2026-12-03-simplification-of-the-agent-system`](../architecture/decisions/2026-12-03-simplification-of-the-agent-system.md)): scope updated.
- 2026-12-04T12:00Z done by copilot / parent-session (opus): Infrastructure gaps are work records; anima part is out of scope
- 2026-12-04T06:30Z done by copilot / parent-session (opus) in the backlog triage: the gaps of infrastructure are work records (gap-001 to gap-010); the part of anima waits with anima
