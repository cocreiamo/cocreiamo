---
id: "2026-12-03-operating-model-01-guard-tests-and-static-workflow-analysis-as"
scope: architecture
title: "Guard tests and static workflow analysis as shared required checks (.github), before anything is switched on"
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

# Guard tests and static workflow analysis as shared required checks (.github), before anything is switched on

## Description

Gap 1 of the operating model approved by the founder on 2026-12-03 ([`strategy/operating-model.md`](../architecture/strategy/operating-model.md)); priority 1, in the order of that section.

Guard tests and static workflow analysis as shared required checks (.github), before anything is switched on.

## Log

- 2026-12-03, coordinator-copilot (sonnet) from architecture: simplification decided by the founder ([`2026-12-03-simplification-of-the-agent-system`](../architecture/decisions/2026-12-03-simplification-of-the-agent-system.md)): owner enabling to platform (enabling is an activity of the platform).
- 2026-12-04T12:00Z done by copilot / parent-session (opus): Guards are required checks
- 2026-12-04T06:30Z done by copilot / parent-session (opus) in the backlog triage: the workflow guards run in the root check, behind the one required check
