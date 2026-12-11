---
type: work-item
state: open
owner: platform
assignee:
author: platform / audit-parallelism (sonnet) from cocreiamo
created: "2026-12-04"
priority: normal
scope: shared
satisfies: none
satisfies-reason: "from the parallelism audit of 2026-12-04; the requirements it serves are proposed in the audit and not yet in the model"
outcome: change
links: ["architecture/strategy/parallelism-audit.md"]
touches: ["shared/requirements/**"]
value: 3
time-criticality: 2
risk-reduction: 3
size: 3
---

# Write the parallelism requirements the founder chooses

## Description

The six proposals at the end of the audit (critical path of the commit moment, tests declare their independence, workers follow the declared capacity, checks need no order, a generated file is not edited by two changes, Bazel starts from one environment). Write only the ones the founder accepts, each with its verification, after the work items above give them something to verify.

## Log

- 2026-12-04T15:00Z opened by platform / audit-parallelism (sonnet)
