---
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
assignee:
author: platform / reverse-extraction (sonnet) from .github
created: "2026-12-03"
priority: normal
satisfies: [exposedSecretIsRevokedBeforeItIsExplained]
outcome: change
links: []
touches: []
value: 2
time-criticality: 1
risk-reduction: 3
size: 3
---

# Check the record of an exposed secret orders revoke first

## Description

The order of the acts is read from the record of the incident (`skills/responding-to-an-incident/SKILL.md`, rule 5): a check can require that a record of an exposed secret names the time of the revocation before the time of the explanation. Design it with the postmortem form, after the first postmortem exists.

Acceptance: the check exists with its companion, or the record form is shown not to allow it and this item is closed with that reason.

Requirement: `requirements/exposed-secret-is-revoked-before-it-is-explained.sysml`, followed today, written by the reverse extraction of 2026-12-03.

## Log

- 2026-12-03T00:00Z opened by platform / reverse-extraction (sonnet)
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: security and compliance backlog cut; the work is not planned now (founder, 2026-12-12), and it comes back as a new record when it is needed), founder's approval of 2026-12-12 («si per tutto come consigli»).
