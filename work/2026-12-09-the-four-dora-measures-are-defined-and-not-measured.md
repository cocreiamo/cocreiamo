---
id: "2026-12-09-the-four-dora-measures-are-defined-and-not-measured"
scope: .
title: "Deployment frequency, lead time, change failure rate and recovery time are requirements with no data"
type: work-item
state: open
owner: platform
author: "platform / audit-shared-ci (opus)"
priority: normal
created: "2026-12-09"
satisfies: none
satisfies-reason: "found by the audit of shared, the workflows and architecture; the requirement it serves is named in the description"
outcome: change
links:
  [
    "work/2026-12-03-generate-the-measures-of-the-way-of-working-from-the-files.md",
  ]
touches:
  - ".github/workflows/metrics-series.yml"
  - "architecture/metrics/series.csv"
  - "shared/mise-tasks/metrics/metrics_report.py"
---

# Deployment frequency, lead time, change failure rate and recovery time are requirements with no data

## Description

Found. Four requirements define the measures (`deploymentFrequencyIsMergesToTheMainLinePerWeek`, `changeLeadTimeIsFromFirstCommitToDone`, `changeFailureRateIsDoneItemsWithALinkedProblemReport`, `failedDeploymentRecoveryTimeIsProblemReportOpenedToDone`) and `metrics_report.py` computes them with tests, but the series `architecture/metrics/series.csv` has one line (the header) and the workflow that appends a week is disabled. No measure has a value; nobody can say whether the stabilisation period improves anything.

Severity: major.

Acceptance:

1. One backfilled series for the weeks since 2026-11-27 is committed (the tool reads the history: dispatch it once per week or add a `--since` option), so the four measures have at least a dozen points.
2. The weekly workflow is enabled (see `2026-12-09-the-disabled-workflows-wait-for-a-rebinding-that-now-exists`).
3. The status site or the monthly review shows the four numbers with their thresholds; a measure out of threshold opens a record (rule of the assistant sends only out-of-threshold measures).
4. The definitions are read once for what they do not measure: recovery time uses the problem report, but the deploys of this monorepo are workflow runs, so state whether the run data of the pipeline is the source instead.

Verified by: `mise run metrics:check-series` on the committed series; the values in the next monthly review record.

## Log

- 2026-12-09T00:00Z opened by platform / audit-shared-ci (opus); severity major
- 2026-12-09T00:00Z platform / dora-report (sonnet): the four measures are now read from the run data of GitHub, which settles point 4 of the acceptance: the deploys of this monorepo are the runs of `apply.yml` and the three `deploy-*.yml` on `main`, so the source is the pipeline's runs, not the problem reports. `mise run metrics:report-dora -- --write architecture/metrics/dora.md` (tool `shared/mise-tasks/metrics/dora_report.py`, tests `shared/tests/test_dora_report.py`) wrote the report for 2026-W48 to W50 (W50 partial). New workflow `.github/workflows/dora.yml` runs it with the default read token only (`actions`, `contents`, `pull-requests`: read), keeps the report as an artifact and has the failed-run job; it starts only by hand (schedule commented out) until the founder says yes. Points 1 to 3 stay open: series.csv is unchanged, `metrics-series.yml` stays DISABLED, no threshold is set, and the report is not yet shown on the status site or in the monthly review. The record stays open.
- 2026-12-09T00:00Z platform / dora-report (sonnet): the founder said «OK» in the chat on 2026-12-09 to "the weekly DORA report runs with read-only permissions, no new key; turn it on? thresholds go to the checklist triage". The weekly schedule of `dora.yml` is enabled (Monday 06:11 UTC) and its DISABLED header is removed; the failed-run job stays. Thresholds stay open and go to the triage of the checklists. The record stays open.
