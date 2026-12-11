---
type: work-item
state: open
owner: platform
assignee:
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-04"
priority: normal
satisfies: none
satisfies-reason: "the requirement it serves is named in the description"
outcome: change
links:
  [
    "architecture/decisions/2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices.md",
  ]
touches: [".github/workflows/**"]
value: 5
time-criticality: 3
risk-reduction: 13
size: 3
---

# Turn secret scanning alerts into work records

## Description

The platform scans the whole history of the public repository; its alerts reach no one. A scheduled workflow reads the open alerts with a token of an App that may read them and opens or updates one work record through a pull request, as the due scan does. Serves `wholeHistoryIsScannedForSecretsOnSchedule`.

## Log

- 2026-12-04T12:00Z opened by copilot / parent-session (opus)
