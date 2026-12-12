---
id: "2026-12-09-audit-shared-ci-and-architecture"
scope: .
title: "Audit of shared, the workflows and architecture: the records it created"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: "platform / audit-shared-ci (opus)"
priority: high
created: "2026-12-09"
satisfies: none
satisfies-reason: "an index of the findings of one audit; each record names its own requirement"
outcome: record
links: []
touches:
  - "work/"
value: 3
time-criticality: 2
risk-reduction: 3
size: 1
---

# Audit of shared, the workflows and architecture: the records it created

## Description

Read-only audit of `shared/`, `.github/workflows/`, the root files and `architecture/` for the stabilisation period decided in PR 99. Each gap is one record, small and independent so that agents take them in parallel. Counts: 2 blocker, 13 major, 6 minor (blocker: red now, data at risk, or a check that cannot fail).

Records created:

- blocker: `work/2026-12-09-a-failed-task-in-a-step-that-pipes-to-the-output-file-passes.md`: A task that fails inside the step that tees it to the output file passes the job
- blocker: `work/2026-12-09-red-scheduled-runs-of-the-last-week.md`: Scheduled runs red in the last week: audit log, backup, updates, drift, weekly
- major: `work/2026-12-09-a-failed-scheduled-run-opens-no-work-record.md`: Only the drift workflow opens a work record when it fails; the other twelve scheduled ones do not
- major: `work/2026-12-09-an-automatic-block-has-no-break-glass.md`: No automatic block of the monorepo documents how the founder passes it in an emergency
- major: `work/2026-12-09-checks-whose-tests-have-no-case-that-fails.md`: Fifteen verification tests of shared/ have no companion that feeds them a violation
- major: `work/2026-12-09-fifty-four-approved-requirements-are-verified-by-nothing-yet.md`: 54 requirements of shared/ are approved and their only verification is on the pending list
- major: `work/2026-12-09-glue-in-workflows-has-no-test-of-its-failure-case.md`: Shell glue of workflows without a test that makes it fail
- major: `work/2026-12-09-scorecard-5-7-and-the-osps-baseline-level-1-have-no-owner.md`: OpenSSF Scorecard 5.7 and the OSPS Baseline level 1: exceptions are not written, items are not tracked
- major: `work/2026-12-09-the-check-of-the-pipe-is-a-class-not-an-instance.md`: A check that every run step that pipes stops on the first failing command
- major: `work/2026-12-09-the-ci-critical-path-is-384-seconds-against-300.md`: The commit moment takes a median 384 s against a budget of 300 s: the weekly check is red
- major: `work/2026-12-09-the-core-budget-alert-is-never-seen-and-its-companion-asserts-nothing.md`: shared/AGENTS.md is 188 bytes over its 6000-byte budget, the alert is a pytest warning, and its companion cannot fail
- major: `work/2026-12-09-the-disabled-workflows-wait-for-a-rebinding-that-now-exists.md`: Due, review and metrics-series are disabled until the Environment updates is entered: it now holds the App credentials
- major: `work/2026-12-09-the-four-dora-measures-are-defined-and-not-measured.md`: Deployment frequency, lead time, change failure rate and recovery time are requirements with no data
- major: `work/2026-12-09-the-pending-list-has-146-verifications.md`: The list of verifications without a test has 146 entries, 40 percent of the 366
- major: `work/2026-12-09-wire-the-bazel-remote-cache-in-bazelrc-and-ci.md`: The Bazel remote cache is not wired on the client side: .bazelrc has only a disk cache
- minor: `work/2026-12-09-applied-in-of-52-decisions-points-at-files-that-do-not-exist.md`: applied_in of 52 decisions names 60 paths that resolve nowhere
- minor: `work/2026-12-09-open-gaps-of-the-12207-and-29148-profiles-have-no-order.md`: Eight 29148 gaps and the 12207 profile are open with no order and no owner during the stabilisation period
- minor: `work/2026-12-09-skills-and-readmes-name-things-that-are-gone.md`: Skills and agent files that contradict the code or point at nothing
- minor: `work/2026-12-09-twenty-three-learnings-are-captured-and-never-became-a-rule.md`: 23 learnings have the status captured: no rule, form or check yet
- minor: `work/2026-12-09-work-check-does-not-resolve-the-requirements-a-record-satisfies.md`: The work check does not resolve satisfies: items 02, 05 and 22 cite requirements that are not in a repository model
- minor: `work/2026-12-09-work-records-already-done-or-never-startable.md`: Open work records whose work is already done on the platform: propose closing

Records updated (a Log line each): `work/2026-12-04-ci-critical-path.md`, `work/2026-12-04-serve-the-bazel-remote-cache-from-the-build-cache.md`, `work/2026-12-04-register-the-openssf-best-practices-badge.md`.

Not recorded because already covered: the Bazel server side of the remote cache; the open 29148 gap records (ordered in the record on open gaps).

Done when every record above is closed or dropped; verified by `mise run work:check`.

## Log

- 2026-12-09T00:00Z opened by platform / audit-shared-ci (opus)
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: the founder cut the documentation and governance backlog to what is needed now), founder's approval of 2026-12-12 («si per tutto come consigli»).
