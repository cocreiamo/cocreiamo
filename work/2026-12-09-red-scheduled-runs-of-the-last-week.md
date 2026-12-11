---
id: "2026-12-09-red-scheduled-runs-of-the-last-week"
scope: .
title: "Scheduled runs red in the last week: audit log, backup, updates, drift, weekly"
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
  - ".github/workflows/audit-log.yml"
  - ".github/workflows/backup.yml"
  - ".github/workflows/updates.yml"
  - ".github/workflows/drift.yml"
  - ".github/workflows/weekly.yml"
value: 8
time-criticality: 13
risk-reduction: 8
size: 8
---

# Scheduled runs red in the last week: audit log, backup, updates, drift, weekly

## Description

Found by reading the runs of the schedule event from 2026-12-04 to 2026-12-08 (`gh run list --event schedule`) and their failed steps. Fifteen scheduled runs failed; none opened a work record (see `2026-12-09-a-failed-scheduled-run-opens-no-work-record`). Classes as `skills/triaging-a-failed-run` names them:

1. Audit log (5 runs, 2026-12-05 to 2026-12-08, every day): infrastructure task `audit:fetch-edge-log`; the decryption step prints `error loading config: no matching creation rules found` and the read of the object fails with 403, the identity `pipeline-audit` lacking `storage.objects.get`. Class: infrastructure (our own credentials); owner: the infrastructure audit (`2026-12-04-read-the-github-organization-audit-log-by-the-api`, `2026-12-04-give-the-read-only-edge-token-the-audit-log-permission`).
2. Backup (2 runs, 2026-12-07 and 2026-12-08): the tool calls `https://api.github.com/user` and gets 401 Unauthorized, so the token it is given cannot read the organization. Class: infrastructure (credential). The nightly backup of the organization has not run for two nights: data at risk.
3. Updates (5 runs, every day since 2026-12-04): Renovate reports `Repository has unknown error (repository=cocreiamo/cocreiamo-private)`, `platform-unknown-error`. Class: unknown, to be reported as such until the token and the installation on the private monorepo are read.
4. Drift (3 runs, 2026-12-04, 2026-12-06, 2026-12-07): task `pipeline:leak-check` fails in the plan of every unit. Class: real regression or infrastructure, to be read.
5. Weekly (2026-12-07): the job `critical-path / check` fails: the median of the commit moment is 384 s against the budget of 300 s (see `2026-12-04-ci-critical-path`); a second job of that run (`branches / check`) printed timeouts to the hardening service, not a failure.

Severity: blocker (red now; a backup that did not run is data at risk).

Acceptance: each of the five has a triage line in this Log (run, class, evidence, act) and either a fix or its own record with an owner; the next scheduled run of each is green or its record is open. Items 1, 2 and 4 are infrastructure units: the infrastructure audit owns the fix, this record owns that nothing stays unlabelled.

Verified by: `gh run list --event schedule --limit 30` showing the next run of each workflow green or linked to a record.

## Log

- 2026-12-09T00:00Z opened by platform / audit-shared-ci (opus); severity blocker
