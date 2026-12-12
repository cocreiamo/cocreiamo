---
id: "2026-12-03-the-metrics-series-also-enters-anima-observability"
scope: architecture
title: "The metrics series also enters Anima's native observability"
type: work-item
state: dropped
closed: "2026-12-12"
owner: product
author: author / iso12207-gaps (opus)
created: "2026-12-03"
satisfies: [theProductObservabilityHoldsEveryLineOfTheMetricsSeries]
links:
  - "work/2026-12-03-epic-migration-to-the-operating-model.md"
  - "work/2026-12-03-operating-model-06-metrics-generated-from-end-of-task-records.md"
  - "metrics/series.csv"
value: 2
time-criticality: 1
risk-reduction: 1
size: 8
---

# The metrics series also enters Anima's native observability

## Description

Anima's own observability reads the series from the recorded file in git, its one source of truth, and keeps no copy (decision `2026-12-10-content-ledger-and-logs-are-three-flows-apart`). Acceptance: every line of the series is readable in Anima, read from the file.

When: Anima has native observability and the founder decides on dogfooding.

## Log

- 2026-12-03, author / iso12207-gaps (opus): opened as `future` on the founder's approval of the series («si ok»), linked from the epic.
- 2026-12-06, lane 4c (sonnet) from cocreiamo: the capability is written as the proposed requirements `theProductObservabilityHoldsEveryLineOfTheMetricsSeries`, `aDifferenceFromTheRecordedSeriesFailsTheCopyCheck` in `shared/requirements/`, with the verification pending, so that it stays visible as not yet satisfied; the item stays `future`.
- 2026-12-10, lane three-flows (sonnet) from cocreiamo: the copy is dropped by the founder's decision `2026-12-10-content-ledger-and-logs-are-three-flows-apart` («ok tutto si. registro consumi ora ad oggi»); `aDifferenceFromTheRecordedSeriesFailsTheCopyCheck` is superseded by that record and removed, and the remaining requirement reads the recorded series.
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (dropped, superseded), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. about Anima's native observability of the old anima requirements, withdrawn on 2026-12-11 (anima restarts from scratch)
