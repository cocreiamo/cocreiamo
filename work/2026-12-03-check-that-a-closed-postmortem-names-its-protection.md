---
type: work-item
state: open
owner: platform
assignee:
author: platform / reverse-extraction (sonnet) from .github
created: "2026-12-03"
priority: normal
satisfies: [incidentIsRecordedBeforeAnyFixAndClosedWithAProtection]
outcome: change
links: []
touches: []
---

# Check that a closed postmortem names its protection

## Description

When the form of a postmortem is fixed (`postmortems/README.md` in `cocreiamo/architecture`), add a check that a closed postmortem names the protection (a rule, a check or a work item) and that the incident record is older than its fix. The check runs where the records are; this item gives it its requirement and its test.

Acceptance: the check exists with its companion; the pending entry is removed.

Requirement: `requirements/incident-is-recorded-before-any-fix-and-closed-with-a-protection.sysml`, followed today, written by the reverse extraction of 2026-12-03.

## Log

- 2026-12-03T00:00Z opened by platform / reverse-extraction (sonnet)
