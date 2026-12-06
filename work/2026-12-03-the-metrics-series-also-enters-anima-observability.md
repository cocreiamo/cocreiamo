---
id: "2026-12-03-the-metrics-series-also-enters-anima-observability"
scope: architecture
title: "The metrics series also enters Anima's native observability"
type: work-item
state: future
owner: product
author: author / iso12207-gaps (opus)
created: "2026-12-03"
satisfies:
  [
    theNativeObservabilityOfTheProductHoldsEveryLineOfTheMetricsSeries,
    aDifferenceBetweenTheCopyAndTheRecordedSeriesFailsTheCheckOfTheCopy,
  ]
links:
  - "work/2026-12-03-epic-migration-to-the-operating-model.md"
  - "work/2026-12-03-operating-model-06-metrics-generated-from-end-of-task-records.md"
  - "metrics/series.csv"
---

# The metrics series also enters Anima's native observability

## Description

Feed the same series into Anima's own observability, with git staying the reference copy: the series file is never replaced, only copied. Acceptance: every line of the series is readable in Anima, and a difference with the file is a fault of the copy.

When: Anima has native observability and the founder decides on dogfooding.

## Log

- 2026-12-03, author / iso12207-gaps (opus): opened as `future` on the founder's approval of the series («si ok»), linked from the epic.
- 2026-12-06, lane 4c (sonnet) from cocreiamo: the capability is written as the proposed requirements `theNativeObservabilityOfTheProductHoldsEveryLineOfTheMetricsSeries`, `aDifferenceBetweenTheCopyAndTheRecordedSeriesFailsTheCheckOfTheCopy` in `shared/requirements/`, with the verification pending, so that it stays visible as not yet satisfied; the item stays `future`.
