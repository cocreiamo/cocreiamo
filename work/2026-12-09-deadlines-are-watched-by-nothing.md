---
type: work-item
state: open
owner: platform
assignee:
author: audit / platform-folders (sonnet) from cocreiamo
created: "2026-12-09"
priority: high
scope: infrastructure
satisfies: none
satisfies-reason: "a gap found by the audit of the platform folders; it satisfies no requirement and may add or complete some"
outcome: change
links: ["work/2026-12-03-monorepo-rebind-the-pipeline-and-the-deploys.md"]
touches: ["infrastructure/deadlines.yaml", ".github/workflows/due.yml"]
value: 13
time-criticality: 13
risk-reduction: 13
size: 3
---

# The dates of deadlines.yaml are watched by nothing: the daily scan is disabled

## Description

Severity: blocker. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

Found by reading `.github/workflows/due.yml` and the runs of the repository on 2026-12-09. The workflow that turns the dates written in files into work records has only `workflow_dispatch` as trigger: its header says it is disabled in the import until the Environment `updates` is entered from this repository. That Environment exists now (the drift workflow uses it), so the reason has gone, but the schedule was never put back. Nothing therefore reminds anyone of `infrastructure/deadlines.yaml`: a domain registration of a client expires on 2026-12-26 (17 days from this audit), more renewals follow in January and February 2027, and the shared hosting of two sites ends on 2027-04-14. Requirement R36 (deadlines watched) is also on the list of verifications without a test (`infrastructure/tests/pending.toml`), so no check can fail either.

Acceptance:

1. `due.yml` runs every day (the cron already written in its header) and a manual run opens one pull request holding a work record for every date within its window, including the 2026-12-26 renewal.
2. A failed run of the scan is reported as the scheduling-checks rule says (see the record on scheduled runs that report nothing).
3. `test_R36_deadlines_watched` exists, leaves the list of pending tests, and fails when a date of `deadlines.yaml` that falls due would produce no record (a test over a fixture with a date in the past).

Verified by: a run of the workflow whose pull request is read; the test; the entry leaving `tests/pending.toml`.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
