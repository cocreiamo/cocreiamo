---
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
assignee:
author: audit / platform-folders (sonnet) from cocreiamo
created: "2026-12-09"
priority: high
scope: infrastructure
satisfies: none
satisfies-reason: "a gap found by the audit of the platform folders; it satisfies no requirement and may add or complete some"
outcome: change
links: []
touches:
  - ".github/workflows/backup.yml"
  - ".github/workflows/audit-log.yml"
  - ".github/workflows/updates.yml"
  - "infrastructure/tests/repository/**"
value: 8
time-criticality: 8
risk-reduction: 8
size: 5
---

# A failed scheduled run of the infrastructure opens no work item; only the drift check does

## Description

Severity: major. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

Rule 1 of the skill `scheduling-checks`: a scheduled run that fails opens a work item through a pull request, or updates the open one. Read on 2026-12-09, only `drift.yml` does (its `report` job). `backup.yml`, `audit-log.yml`, `updates.yml`, `mirror.yml`, `interfaces.yml` and `weekly.yml` have no such step, and the rule's own enforcer ("each repository writes a test over its scheduled workflows") does not exist. The effect is visible in the runs: Audit log failed on four days, Updates failed on every scheduled run since 2026-12-04, Backup failed on both of its runs, Weekly failed on 2026-12-07, and nobody was told by any channel except the red mark in the Actions tab. (Another record audits the workflows of `shared/`; this one is the part of the infrastructure's own schedules: backup, audit log, updates, drift.)

Acceptance:

1. One reusable job (or step) records a failed scheduled run in a work record by pull request, naming the workflow, the run and the first failed step, and updating the open record instead of opening a second one.
2. Every scheduled workflow of the repository calls it.
3. A test reads every workflow with a `schedule` trigger and fails when one lacks the call; a second test feeds the job a failed run and shows the record is written once and updated on the second failure.

Verified by: the two tests; one deliberately failed manual run per workflow in a branch showing the record.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (dropped, duplicate), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. Same acceptance (one reusable record-on-failure job plus a test over every schedule) as 2026-12-09-a-failed-scheduled-run-opens-no-work-record, which is the broader one and stays.
