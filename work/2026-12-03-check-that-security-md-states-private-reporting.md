---
type: work-item
state: open
owner: platform
assignee:
author: platform / reverse-extraction (sonnet) from .github
created: "2026-12-03"
priority: normal
satisfies: [vulnerabilityReportIsTakenPrivatelyAndAcknowledged]
outcome: change
links: []
touches: []
value: 3
time-criticality: 2
risk-reduction: 5
size: 2
---

# Check that SECURITY.md states private reporting

## Description

Only the part that is a file can be checked: every repository of the organization has a security policy that names private reporting and the acknowledgement time. The acknowledgement itself is a promise kept by people.

Acceptance: a check fails on a repository whose security policy is missing or does not name private reporting; the pending entry is removed.

Requirement: `requirements/vulnerability-report-is-taken-privately-and-acknowledged.sysml`, followed today, written by the reverse extraction of 2026-12-03.

## Log

- 2026-12-03T00:00Z opened by platform / reverse-extraction (sonnet)
