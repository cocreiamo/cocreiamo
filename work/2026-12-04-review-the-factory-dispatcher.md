---
type: work-item
state: open
owner: platform
assignee:
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-04"
priority: normal
scope: shared
satisfies: none
satisfies-reason: "the requirement it serves is named in the description"
outcome: change
links:
  [
    "architecture/decisions/2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices.md",
  ]
touches: ["shared/mise-tasks/factory/**", "shared/policy/factory.toml"]
value: 3
time-criticality: 2
risk-reduction: 3
size: 5
---

# Review the factory dispatcher

## Description

The local dispatcher of agents came from the old product repository as it was (`shared/mise-tasks/factory/`, `shared/policy/factory.toml`), as the founder asked, to be reviewed. Its observer (`agents:observe`), its tests and its two thresholds (`dispatcherWakesOneRunPerEvent`, `agentIsLaunchedUnderMemoryCap`) stayed in that repository. Decide with the founder whether it stays; if it does, bring the observer, the requirements and the tests.

## Log

- 2026-12-04T12:00Z opened by copilot / parent-session (opus)
