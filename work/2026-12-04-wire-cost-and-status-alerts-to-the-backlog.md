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
value: 8
time-criticality: 5
risk-reduction: 13
size: 5
---

# Wire cost and status alerts to the backlog

## Description

Budgets of the clouds and the status checks of `infrastructure/monitoring` notify an inbox today. Route each to a workflow that opens or updates one work record through a pull request, as the due scan does. Serves `costAndStatusAlertsBecomeWorkRecords`. Done when a test alert of each kind produces its record.

## Log

- 2026-12-04T12:00Z opened by copilot / parent-session (opus)
- 2026-12-09T11:00Z audit / platform-folders (sonnet) from cocreiamo: audit of the platform folders (major): Finding: the status Worker has no path to the maintainer. A site that goes down is shown on a page and recorded in the database, and nothing opens a record or sends a message; the only message the maintainer can receive from the platform's own checks is the drift heartbeat. The page also keeps showing the last state when the checks stop (record `the-status-page-says-up-when-the-checks-have-stopped`). Acceptance added: a site down for more than fifteen minutes, and checks stale for more than fifteen minutes, each produce one record (or one message) and only one until it recovers.
