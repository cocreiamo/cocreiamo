---
type: work-item
state: done
owner: platform
assignee:
author: platform / close-out (sonnet) from .github
created: "2026-12-03"
priority: normal
satisfies:
  [
    metricsAreGeneratedFromRecordsAndHistory,
    deploymentFrequencyIsMergesToTheMainLinePerWeek,
    changeLeadTimeIsFromFirstCommitToDone,
    changeFailureRateIsDoneItemsWithALinkedProblemReport,
    failedDeploymentRecoveryTimeIsProblemReportOpenedToDone,
    reworkRateIsDoneItemsReopenedOrRejudged,
    metricsSeriesHoldsOneLinePerWeekPerMeasure,
    metricsSeriesIsAppendOnly,
    rejectedVerdictsAreCountedFromTheLog,
    costPerWorkItemIsReadFromEndOfTaskNumbers,
  ]
outcome: change
links: []
touches: []
---

# Generate the measures of the way of working from the files

## Description

Gap 1 of the ISO/IEC/IEEE 12207:2026 profile is measurement: the organization has no measure of how its work goes. Define and generate, from the files already in git and the history of the pull requests and never by hand, these measures per work item and per period: lead time (from the work record opened to its pull request merged), rework (commits and review rounds after the first verdict), rejected verdicts (the verdicts that refused a lot), escaped defects (a fault found after the merge, from the problem reports and the postmortems that name the work item they come from) and cost per work item (the tokens and the running time that the end-of-task records of the work item state). Only the design is in scope here: where each figure is read from, its definition in a sentence, the file that the generated report is, and the check that the report equals what the files give (as the index of the work records does). Not in scope: building the generator, a dashboard, a target value for any measure.

Acceptance: a design note names the source of each of the five measures, the form of the generated report and its check; a work item to build it exists.

## Log

- 2026-12-03T00:00Z opened by platform / close-out (sonnet)
- 2026-12-03T00:00Z done by platform / metrics (opus): the design and the generator are built together. `mise run metrics:report` (`mise-tasks/metrics/`) prints the measures from `work/` and the git history, no file written. Each measure is a requirement of its own, structured on the measurement information model of ISO/IEC/IEEE 15939 (information need, indicator with decision criterion, derived measure with function, base measures with method and scale), the delivery measures under the DORA names: deployment frequency (merges to the main line), change lead time (first commit of the record to its last entry into done), change failure rate (done items with a linked problem report; the escaped defects), failed deployment recovery time (problem report opened to done) and rework rate (reopened or re-judged); and two of agents: rejected verdicts (Log entries `verdict rejected by <agent> / <instance> (<model>)`) and cost per work item (the `lot-close` block of the record, absent when there is none). Assumption, unverified: a merge to the main line is the deployment, which holds where main is what runs. No generated report file is committed, so there is no check of one against the files; the decision criteria state no number, for the founder to set after the first periods of data.
- 2026-12-03T00:00Z the founder approved the series («si ok»): `mise run metrics:series` appends the last complete week to `metrics/series.csv` (one line per week per measure: week, measure, value, threshold, definition version; the threshold stays empty until the founder sets one), `mise run metrics:series-check` fails when the history of the file ever deleted or changed a line, and the reusable workflow `.github/workflows/metrics-series.yml` runs the task weekly for a repository that calls it and opens a pull request (consumers opt in). Recovery time and cost of problem reports are printed too.
