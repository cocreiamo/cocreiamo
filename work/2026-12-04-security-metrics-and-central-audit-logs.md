---
type: work-item
state: open
owner: platform
assignee:
author: copilot / parent-session (opus) from cocreiamo
created: "2026-12-04"
priority: low
scope: architecture
satisfies: none
satisfies-reason: "from the gap report against OpenSSF Scorecard, Best Practices, SLSA and OWASP DSOMM of 2026-12-04; the requirements it serves are named in the description"
outcome: change
links:
  [
    "architecture/decisions/2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices.md",
  ]
touches: ["architecture/metrics/**"]
---

# Security metrics and central audit logs

## Description

Weekly series of open vulnerabilities by severity, time to patch and libyear in the metrics series; the organization's audit log and the cloud audit log exported to one log store. Closes six DSOMM activities; builds on `metrics-series-holds-one-line-per-week-per-measure`.

## Log

- 2026-12-04T06:00Z opened by copilot / parent-session (opus) from the external checklists gap report
