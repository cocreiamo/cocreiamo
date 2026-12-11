---
id: "2026-12-04-collect-logs-and-metrics-of-the-workers"
scope: architecture
title: "DSOMM gap: logs and metrics of the Workers"
type: work-item
state: open
owner: platform
author: author / architecture-profile-dsomm (sonnet) from cocreiamo
priority: low
created: "2026-12-04"
satisfies: [conformanceByProfile]
links:
  - "architecture/compliance/README.md"
  - "work/2026-12-04-compliance-profile-owasp-dsomm-5-1-0.md"
  - "work/2026-12-04-security-metrics-and-central-audit-logs.md"
  - "services/build-cache/model/requirements/refusal-names-failed-condition.sysml"
value: 3
time-criticality: 2
risk-reduction: 5
size: 8
---

# DSOMM gap: logs and metrics of the Workers

## Description

The Workers log to their platform and the refusals of the writing services name the failed condition, but no log of an application reaches a central store and no metric counts refusals or requests over time. Ship the logs of the Workers to the store that the work item on central audit logs sets up, and count refusals per reason as a metric read from it.

Activities of the profile ([`2026-12-04-compliance-profile-owasp-dsomm-5-1-0`](2026-12-04-compliance-profile-owasp-dsomm-5-1-0.md)) that this record closes, identified by dimension, sub-dimension, level and the start of the activity id:

- Information Gathering / Logging / level 2, `fe875e17`: No central store for the logs of the Workers.
- Information Gathering / Monitoring / level 1, `e9a6d403`: No count of refusals or of requests over time.

Done when a Worker's exceptions and refusals can be read in one place and counted per week.

## Log

- 2026-12-04T09:53Z opened by author / architecture-profile-dsomm (sonnet) from cocreiamo: gap of the profile of OWASP DSOMM 5.1.0
