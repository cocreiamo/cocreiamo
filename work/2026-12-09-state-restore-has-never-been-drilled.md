---
type: work-item
state: open
owner: platform
assignee:
author: audit / platform-folders (sonnet) from cocreiamo
created: "2026-12-09"
priority: normal
scope: infrastructure
satisfies: none
satisfies-reason: "a gap found by the audit of the platform folders; it satisfies no requirement and may add or complete some"
outcome: change
links: []
touches:
  - "infrastructure/docs/runbooks/state.md"
  - "infrastructure/docs/baseline.md"
  - ".github/workflows/"
value: 8
time-criticality: 3
risk-reduction: 20
size: 8
---

# A restore of the state is written down and never exercised

## Description

Severity: major. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

`infrastructure/docs/baseline.md` says it plainly: "the procedure to bring a state back is written, and no scheduled run restores one to see that it works". The state of every unit (the platform's only record of what exists) and the saved plans live in one bucket with versions; requirement `earlier-state-restorable` is claimed and its test only reads the procedure. A restore that fails on the day (a key permission missing, a version older than the retention, a command changed) would be found while the platform is down.

Acceptance:

1. A scheduled drill (monthly) copies one version of one unit's state of the day before into a scratch object in a bucket path the pipeline owns, decrypts it with the key of the state, and checks it parses and lists the same resource addresses as the live state (names only, never values).
2. The drill never writes the live object and never prints a value.
3. A failure of the drill is reported as in the record on scheduled runs, and the drill has a heartbeat.
4. The runbook names the drill and the date of the last green run.

Verified by: two green runs; a test that the drill task refuses to name the live object as its target; the failing case tested with a corrupt scratch object.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
