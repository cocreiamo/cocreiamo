---
type: work-item
state: dropped
closed: "2026-12-12"
owner: founder
assignee:
author: copilot / subagent (sonnet) from cocreiamo
created: "2026-12-04"
priority: normal
scope: infrastructure
satisfies: none
satisfies-reason: "the founder asked for the audit log of the hosting organization to be read daily by its API and kept with the others; the API is not available on the current plan, so no check can be written yet"
outcome: record
links:
  - architecture/decisions/2026-12-04-patch-times-coverage-floors-and-central-audit-logs.md
touches:
  - infrastructure/mise-tasks/audit/**
  - .github/workflows/audit-log.yml
value: 3
time-criticality: 2
risk-reduction: 5
size: 1
---

# Read the GitHub organization audit log by the API

## Description

The founder agreed on 2026-12-04 to read the audit log of the GitHub organization every day through the API and keep it in the 400-day archive in Europe, like the edge platform log. It cannot be done on the current plan: the organization is on the team plan, and the call `GET /orgs/{org}/audit-log` answered 404 on 2026-12-04, with the vendor's page naming Enterprise Cloud for that API (read on that day, not re-read). The settings page shows a log of the last 180 days to an owner on any plan, but no API reaches it.

The founder decides one of:

1. Move the organization to the plan that has the API (a recurring cost per seat; the price is not recorded here and is to be read from the vendor on the day).
2. Keep reading the log by hand from the settings page when an incident needs it, and say so in the security case.

When 1 is chosen, the task `audit:fetch-edge-log` is the pattern: a reader that prints only counts, encrypts the entries and copies them to the archive bucket (`infrastructure/bootstrap/audit-log.tf`); the token needs the organization permission to read the audit log, which is a line for the platform.

## Log

- 2026-12-04T14:00Z opened by copilot / subagent (sonnet): the plan and the 404 were read with the founder's own sign-in on 2026-12-04; no workflow is written because it would fail every day.
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: security and compliance backlog cut; the work is not planned now (founder, 2026-12-12), and it comes back as a new record when it is needed), founder's approval of 2026-12-12 («si per tutto come consigli»).
