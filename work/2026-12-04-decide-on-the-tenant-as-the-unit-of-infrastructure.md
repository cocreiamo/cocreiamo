---
type: work-item
state: done
closed: "2026-12-12"
owner: platform
assignee:
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-04"
priority: normal
scope: infrastructure
satisfies: none
satisfies-reason: "a decision of the founder on a design; it satisfies no requirement yet"
outcome: record
links:
  [
    "architecture/strategy/tenant-as-the-unit.md",
    "architecture/decisions/2026-12-04-layered-units-stay-unwired-and-a-tenant-as-the-unit-study-is-prepared.md",
  ]
touches: ["infrastructure/**"]
value: 8
time-criticality: 5
risk-reduction: 5
size: 1
---

# Decide on the tenant as the unit of infrastructure

## Description

The founder asked for a design study on making each tenant one cell (one state, one plan, one apply) and keeping only the platform shared. The study is `architecture/strategy/tenant-as-the-unit.md`. Done when the founder has answered the yes or no lines of its section 7 and the answers are recorded as a decision; a yes opens the work items of the migration (section 5.6), a no closes this item and keeps the layers as they are.

## Log

- 2026-12-04T12:00Z opened by copilot / parent-session (opus)
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (done), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. decision architecture/decisions/2026-12-04-the-tenant-is-the-unit-of-infrastructure-and-the-migration-is-one-pull-request.md exists and infrastructure/cells/ was built from it
