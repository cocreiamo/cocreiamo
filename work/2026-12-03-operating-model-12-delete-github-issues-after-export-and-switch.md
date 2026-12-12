---
id: "2026-12-03-operating-model-12-delete-github-issues-after-export-and-switch"
scope: architecture
title: "Delete GitHub issues after export and switch issues off (platform)"
type: work-item
state: done
closed: "2026-12-12"
owner: platform
author: coordinator
priority: high
created: "2026-12-03"
satisfies: none
satisfies-reason: "The requirement this item serves is not written yet; the reverse extraction (2026-12-03-reverse-extraction-of-implied-requirements) derives it."
links:
  - "strategy/operating-model.md"
value: 3
time-criticality: 3
risk-reduction: 2
size: 2
---

# Delete GitHub issues after export and switch issues off (platform)

## Description

Gap 12 of the operating model approved by the founder on 2026-12-03 ([`strategy/operating-model.md`](../architecture/strategy/operating-model.md)); priority 12, in the order of that section.

Delete GitHub issues after export and switch issues off (platform).

## Log

- 2026-12-03, coordinator-copilot (sonnet) from architecture: simplification decided by the founder ([`2026-12-03-simplification-of-the-agent-system`](../architecture/decisions/2026-12-03-simplification-of-the-agent-system.md)): checked, no change.
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (done), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. infrastructure/source-control/repositories.tf sets has_issues = false (and infrastructure/repositories.json); .github/ISSUE_TEMPLATE files remain, harmless
