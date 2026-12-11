---
id: "2026-12-09-fifty-four-approved-requirements-are-verified-by-nothing-yet"
scope: .
title: "54 requirements of shared/ are approved and their only verification is on the pending list"
type: work-item
state: open
owner: platform
author: "platform / audit-shared-ci (opus)"
priority: high
created: "2026-12-09"
satisfies: none
satisfies-reason: "found by the audit of shared, the workflows and architecture; the requirement it serves is named in the description"
outcome: change
links: []
touches:
  - "shared/requirements/"
  - "shared/tests/test_model.py"
  - "shared/tests/pending.toml"
value: 8
time-criticality: 3
risk-reduction: 8
size: 20
---

# 54 requirements of shared/ are approved and their only verification is on the pending list

## Description

Found by joining `shared/requirements/*.sysml` with `shared/tests/pending.toml`: of the 146 verifications without a test, 54 belong to requirements whose status is `approved`; `baseline.toml` holds no requirement at all. "Approved" reads as "verified" to a reader of the model, while `mise run check` passes because `pending` counts as a way to meet rule 10. Among them are rules that every agent relies on (see the core: `Verify before claiming`, the denied-action rules, the one-way-door session hook).

Severity: major.

Acceptance:

1. A requirement `approved` whose verification is pending shows as such in the generated view (`model:matrix` or a new column of `requirements:trace`): "approved, unverified".
2. A new check fails when a requirement is set to `baselined` while its verification is pending (rule 19 of the model).
3. The 54 are ordered into batches (owner and moment) in this Log, each batch a record for the swarm; see `2026-12-09-the-pending-list-has-146-verifications`.

Verified by: the check of point 2 with its `_detects_violation` companion; the count of "approved, unverified" printed by `mise run requirements:trace`.

## Log

- 2026-12-09T00:00Z opened by platform / audit-shared-ci (opus); severity major
