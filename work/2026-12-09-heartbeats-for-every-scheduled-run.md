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
links:
  - "work/2026-11-28-gap-008-healthchecks-read-key-cannot-read-a-check.md"
  - "work/2026-12-04-wire-cost-and-status-alerts-to-the-backlog.md"
touches:
  - "infrastructure/monitoring/**"
  - ".github/workflows/backup.yml"
  - ".github/workflows/audit-log.yml"
value: 8
time-criticality: 8
risk-reduction: 8
size: 3
---

# Only the drift check has a heartbeat: a schedule that stops or runs hours late goes unseen

## Description

Severity: major. Audit of the platform folders of 2026-12-09 (summary: `work/2026-12-09-audit-platform-folders.md`).

`infrastructure/monitoring/heartbeat.tf` describes one check, for the daily drift check (grace two hours). The runs of 2026-12-07 to 2026-12-09 show why a heartbeat matters and why two hours is not enough for the others: the Backup workflow, scheduled at 02:17 UTC, started at 11:28 on 12-07 and at 13:08 on 12-08, and had not started at all by 10:30 on 12-09; Audit log, scheduled at 04:41, started at 15:52 on 12-08. GitHub also disables a schedule after 60 days without activity in a public repository, which only a heartbeat notices. The upkeep runbook lists that as a maintainer task with no automatic signal.

Acceptance:

1. A check as code for each of: backup, audit log, updates, with a grace taken from the lateness observed over at least two weeks (the figure recorded in the unit), and the email channel of the maintainer.
2. Each workflow pings only after its last step succeeds (not on failure, not on start), through one shared task, like `pipeline:heartbeat`.
3. A test per workflow that the ping is the last step and is conditioned on success; a test that a missing ping address fails the task with a message (the existing test of the heartbeat is the model).
4. A trial: a run with the ping removed on a branch produces the maintainer's message within the grace.

Verified by: the tests; the trial recorded in the Log; the plan of the monitoring unit with no difference.

## Log

- 2026-12-09T11:00Z opened by audit / platform-folders (sonnet) from cocreiamo
