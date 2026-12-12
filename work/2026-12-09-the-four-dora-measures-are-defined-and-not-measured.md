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
value: 5
time-criticality: 3
risk-reduction: 5
size: 5
---

# Deployment frequency, lead time, change failure rate and recovery time are requirements with no data

## Description

Found. Four requirements define the measures (`deploymentFrequencyIsMergesToTheMainLinePerWeek`, `changeLeadTimeIsFromFirstCommitToDone`, `changeFailureRateIsDoneItemsWithALinkedProblemReport`, `failedDeploymentRecoveryTimeIsProblemReportOpenedToDone`) and the metrics report (`metrics-report.ts` in `shared/tools/src/bin/`) computes them with tests, and `.github/workflows/dora.yml` reports the four measures weekly from the pipeline runs, but the series `architecture/metrics/series.csv` has one line (the header) and the workflow that appends a week is disabled. No measure has a value; nobody can say whether the stabilisation period improves anything.

Severity: major.

Acceptance:

1. One backfilled series for the weeks since 2026-11-27 is committed (the tool reads the history: dispatch it once per week or add a `--since` option), so the four measures have at least a dozen points.
2. The weekly workflow `metrics-series.yml` is enabled (see `2026-12-09-the-disabled-workflows-wait-for-a-rebinding-that-now-exists`).
3. The status site or the monthly review shows the four numbers with their thresholds; a measure out of threshold opens a record (only out-of-threshold measures are sent to the founder).
4. The definitions are read once for what they do not measure: recovery time uses the problem report, but the deploys of this monorepo are workflow runs, so state whether the run data of the pipeline (the source of `dora.yml`) is the source instead.

Verified by: `mise run metrics:week` (its series check) on the committed series; the values in the next monthly review record.

## Log

- 2026-12-09T00:00Z opened by platform / audit-shared-ci (opus); severity major
- 2026-12-12T00:00Z platform / backlog-cut-2 (sonnet) from cocreiamo: rewritten to today's vocabulary and files, founder's approval of 2026-12-12 («le cose da riscrivere riscrivile»); intent and acceptance unchanged. The text named metrics_report.py (now metrics-report.ts); the series is still header-only and nothing shows the measures.
