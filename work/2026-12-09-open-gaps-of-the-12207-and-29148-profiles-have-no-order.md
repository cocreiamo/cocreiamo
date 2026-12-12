---
id: "2026-12-09-open-gaps-of-the-12207-and-29148-profiles-have-no-order"
scope: .
title: "Eight 29148 gaps and the 12207 profile are open with no order and no owner during the stabilisation period"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: "platform / audit-shared-ci (opus)"
priority: low
created: "2026-12-09"
satisfies: none
satisfies-reason: "found by the audit of shared, the workflows and architecture; the requirement it serves is named in the description"
outcome: change
links: []
touches:
  - "architecture/model/compliance/"
  - "work/"
value: 2
time-criticality: 1
risk-reduction: 2
size: 2
---

# Eight 29148 gaps and the 12207 profile are open with no order and no owner during the stabilisation period

## Description

Found. The records `2026-12-06-29148-gap-*` (eight open: baseline and change control, assumptions, attributes, measuring the requirements, operational concepts, qualities, two levels, verification methods), `2026-12-06-29148-future-...` (future), `2026-12-06-compliance-profile-29148-2018` (in progress) are open; the 12207 profile has 30 process files and its record is done, with gaps carried as records. The founder decided (PR 99) a stabilisation period; no record says which gaps belong to it. Several overlap the other records of this audit: the baseline gap with `fifty-four-approved-requirements...`, measuring the requirements with the DORA record.

Severity: minor.

Acceptance: each open gap is marked, in its Log, `stabilisation: now`, `after`, or `dropped`, with the reason; at most three are `now`; the others carry a `due` date; the profile matrix (`mise run model:matrix`) prints the count of unmet clauses per profile and that count joins the weekly series.

Verified by: `model:matrix` output in the Log; `work:check`.

## Log

- 2026-12-09T00:00Z opened by platform / audit-shared-ci (opus); severity minor
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: the founder wants minimal requirements; the profiles are not kept), founder's approval of 2026-12-12 («si per tutto come consigli»).
