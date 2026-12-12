---
type: work-item
state: open
owner: platform
assignee:
author: audit / platform-folders (sonnet) from cocreiamo
created: "2026-12-09"
priority: low
scope: infrastructure
satisfies: none
satisfies-reason: "a gap found by the audit of the platform folders; it satisfies no requirement and may add or complete some"
outcome: change
links: []
touches: ["infrastructure/secrets/**", "infrastructure/deadlines.yaml"]
value: 3
time-criticality: 2
risk-reduction: 5
size: 2
---

# Write credentials stay stored (and on a rotation calendar) although nothing reads them

## Description

Severity: minor. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

Read on 2026-12-09: `infrastructure/secrets/apply/` holds a project token of a server hosting provider and its yearly rotation date in `deadlines.yaml`, while no unit, workflow or document of the monorepo uses that provider and the decision is that the organization runs no server of its own. The same folder holds the keys of Apps and a subscription token whose Environments were removed with the old repositories (`secrets/handovers` lists only the updates App and the backup key for the monorepo; the handover note says the fork-sync secrets are deleted after two product pull requests land). An unused write credential is attack surface and a chore.

Acceptance:

1. A list in this record's Log of every file of `secrets/apply/` with the unit, handover or workflow that reads it, or "none".
2. For each "none": revoked at its source by the founder (a person's act, recorded in the Log without a value), the file removed by pull request, its line removed from `deadlines.yaml`; or a reason it stays (an App kept for the product's return).
3. A test fails on a file in `secrets/apply/` that no handover, unit input or documented exception names.

Verified by: the test (with a companion); the shorter `deadlines.yaml`.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
