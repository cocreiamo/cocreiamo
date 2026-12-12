---
id: "2026-12-09-a-failed-scheduled-run-opens-no-work-record"
scope: .
title: "Only the drift workflow opens a work record when it fails; the other twelve scheduled ones do not"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: "platform / audit-shared-ci (opus)"
priority: high
created: "2026-12-09"
satisfies: none
satisfies-reason: "found by the audit of shared, the workflows and architecture; the requirement it serves is named in the description"
outcome: change
links: ["work/2026-12-04-wire-cost-and-status-alerts-to-the-backlog.md"]
touches:
  - ".github/workflows/"
  - "shared/tests/test_workflows.py"
  - "shared/skills/verifying-hosted-first/SKILL.md"
value: 8
time-criticality: 8
risk-reduction: 8
size: 5
---

# Only the drift workflow opens a work record when it fails; the other twelve scheduled ones do not

## Description

Found. The requirement `aFailedScheduledRunOpensOrUpdatesOneWorkRecord` (status proposed) has its verification in `shared/tests/pending.toml` (`test_a_failed_scheduled_run_opens_or_updates_one_work_record`): no test. Of the 13 workflows that carry a `schedule` trigger, only `drift.yml` has a job that writes a record on failure (and it writes into `infrastructure/work`, a path that the monorepo's one backlog `work/` replaced). The skill `scheduling-checks` says "none exists here, because this repository has no scheduled workflow": false, so the text contradicts the code. Fifteen scheduled runs failed in a week and nobody was told (`2026-12-09-red-scheduled-runs-of-the-last-week`).

Severity: major.

Acceptance:

1. One shared step or reusable job (`if: failure()`, a token of the App that proposes updates narrowed to `contents` and `pull-requests`) writes or updates one record in `work/` per workflow, naming what failed and linking the run, and opens one pull request; a second failure of the same workflow updates the open record.
2. A test over every workflow with `schedule:` asserts it calls that step, with its `_detects_violation` companion on a workflow that lacks it; the line leaves `pending.toml`.
3. Who notices a schedule that stopped (GitHub disables schedules of a public repository after 60 days without activity) is a check: a weekly job that reports a scheduled workflow whose last run is older than twice its period.
4. The skill text `scheduling-checks` is corrected to name the test.
5. The drift path writes into `work/`.

Verified by: the test of point 2; a deliberately failing dispatch of one workflow on a branch opening exactly one record.

## Log

- 2026-12-09T00:00Z opened by platform / audit-shared-ci (opus); severity major
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, duplicate of `run-the-test-sheriff-on-failed-runs`, which stays open), founder's approval of 2026-12-12 («si per tutto come consigli»).
