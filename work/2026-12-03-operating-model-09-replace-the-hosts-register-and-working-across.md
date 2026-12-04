---
id: "2026-12-03-operating-model-09-replace-the-hosts-register-and-working-across"
scope: architecture
title: "Replace the hosts register and `working-across-hosts` with `working-modes` (copilot and autonomous, hand-off)"
type: work-item
state: done
closed: "2026-12-04"
owner: platform
author: coordinator
priority: high
created: "2026-12-03"
satisfies: none
satisfies-reason: "The requirement this item serves is not written yet; the reverse extraction (2026-12-03-reverse-extraction-of-implied-requirements) derives it."
links:
  - "strategy/operating-model.md"
---

# Replace the hosts register and `working-across-hosts` with `working-modes` (copilot and autonomous, hand-off)

## Description

Gap 9 of the operating model approved by the founder on 2026-12-03 ([`strategy/operating-model.md`](../architecture/strategy/operating-model.md)); priority 9, in the order of that section.

Replace the hosts register and `working-across-hosts` with `working-modes` (copilot and autonomous, hand-off).

## Scope after the simplification of 2026-12-03

The two modes are copilot (the founder with the copilot, local) and autonomous (deterministic workflows with the author and reviewer identities). See [`2026-12-03-simplification-of-the-agent-system`](../architecture/decisions/2026-12-03-simplification-of-the-agent-system.md).

## Log

- 2026-12-03, coordinator-copilot (sonnet) from architecture: simplification decided by the founder ([`2026-12-03-simplification-of-the-agent-system`](../architecture/decisions/2026-12-03-simplification-of-the-agent-system.md)): owner enabling to platform (enabling is an activity of the platform); scope updated.
- 2026-12-04T12:00Z done by copilot / parent-session (opus): working-modes exists, working-across-hosts and hosts register are gone
- 2026-12-04T06:30Z done by copilot / parent-session (opus) in the backlog triage: the skill working-modes replaced the hosts register and working-across-hosts
