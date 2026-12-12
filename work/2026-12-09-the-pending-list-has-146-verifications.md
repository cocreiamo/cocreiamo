---
id: "2026-12-09-the-pending-list-has-146-verifications"
scope: .
title: "The list of verifications without a test has 146 entries, 40 percent of the 366"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: "platform / audit-shared-ci (opus)"
priority: normal
created: "2026-12-09"
satisfies: none
satisfies-reason: "found by the audit of shared, the workflows and architecture; the requirement it serves is named in the description"
outcome: change
links: ["work/2026-12-04-hook-tests-and-trace-fixture.md"]
touches:
  - "shared/tests/pending.toml"
  - "shared/tests/"
value: 5
time-criticality: 2
risk-reduction: 8
size: 20
---

# The list of verifications without a test has 146 entries, 40 percent of the 366

## Description

Found. `shared/tests/pending.toml` lists 146 verifications of 366 with no test (one more, `analysis_every_state_of_a_record_has_a_way_out`, is met by a record in `requirements/records/`, the only one of inspection or analysis). The list only shrinks, but nothing says when it reaches zero or measures its slope; the file's comments group entries by reason (checked by the platform; needs a hook; needs the founder's yes).

Severity: major.

Acceptance:

1. The list is split by the reason it is pending into sub-records, each of at most ten verifications, named by group (hooks, workflows, agent system, platform-owned, needs the founder's decision), so that agents take them in parallel; this record lists them in its Log.
2. The count and its date are printed by `mise run requirements:trace` and appended to the weekly series (`architecture/metrics/series.csv`) so the distance from zero is visible.
3. An entry whose reason is "platform-owned" names the record that owns it, or leaves the list for `notApplicable` with the reason; no entry stays without an owner.

Verified by: the count in the trace output decreasing in the Log's entries; `mise run requirements:check-set`.

## Log

- 2026-12-09T00:00Z opened by platform / audit-shared-ci (opus); severity major
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, duplicate of `fifty-four-approved-requirements-are-verified-by-nothing-yet`, which stays open), founder's approval of 2026-12-12 («si per tutto come consigli»).
