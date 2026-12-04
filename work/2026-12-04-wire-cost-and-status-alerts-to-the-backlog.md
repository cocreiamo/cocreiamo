---
type: work-item
state: open
owner: platform
assignee:
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-04"
priority: high
scope: infrastructure
satisfies: none
satisfies-reason: "a step of the platform; the requirement it serves is named in the description"
outcome: change
links:
  [
    "architecture/decisions/2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices.md",
  ]
touches: ["infrastructure/monitoring/**", ".github/workflows/**"]
---

# Wire cost and status alerts to the backlog

## Description

Budgets of the clouds and the status checks of `infrastructure/monitoring` notify an inbox today. Route each to a workflow that opens or updates one work record through a pull request, as the due scan does. Serves `costAndStatusAlertsBecomeWorkRecords`. Done when a test alert of each kind produces its record.

## Log

- 2026-12-04T12:00Z opened by copilot / parent-session (opus)
