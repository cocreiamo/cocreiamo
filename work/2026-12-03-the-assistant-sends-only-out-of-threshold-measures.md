---
id: "2026-12-03-the-assistant-sends-only-out-of-threshold-measures"
scope: architecture
title: "The AI assistant sends only the measures that are out of threshold"
type: work-item
state: future
owner: founder
author: author / iso12207-gaps (opus)
created: "2026-12-03"
satisfies: [theAssistantSendsOnlyTheMeasuresBeyondTheirThreshold]
links:
  - "work/2026-12-03-epic-migration-to-the-operating-model.md"
  - "work/2026-12-03-operating-model-06-metrics-generated-from-end-of-task-records.md"
  - "metrics/series.csv"
value: 2
time-criticality: 1
risk-reduction: 1
size: 2
---

# The AI assistant sends only the measures that are out of threshold

## Description

The AI assistant tells the founder only the measures of the series that are beyond their threshold, never the whole series. Acceptance: a measure with an empty threshold is never sent; one beyond its threshold is sent once for its week.

When: the assistant's bot exists.

## Log

- 2026-12-03, author / iso12207-gaps (opus): opened as `future` on the founder's approval of the series («si ok»), linked from the epic.
- 2026-12-06, lane 4c (sonnet) from cocreiamo: the capability is written as the proposed requirement `theAssistantSendsOnlyTheMeasuresBeyondTheirThreshold` in `shared/requirements/`, with the verification pending, so that it stays visible as not yet satisfied; the item stays `future`.
