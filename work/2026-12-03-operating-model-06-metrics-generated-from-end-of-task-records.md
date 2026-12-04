---
id: "2026-12-03-operating-model-06-metrics-generated-from-end-of-task-records"
scope: architecture
title: "Metrics generated from end-of-task records"
type: work-item
state: done
owner: platform
author: coordinator
priority: high
created: "2026-12-03"
satisfies: [measuredPromotion]
links:
  - "strategy/operating-model.md"
---

# Metrics generated from end-of-task records

## Description

Gap 6 of the operating model approved by the founder on 2026-12-03 ([`strategy/operating-model.md`](../architecture/strategy/operating-model.md)); priority 6, in the order of that section.

Metrics generated from end-of-task records.

## Log

- 2026-12-03, coordinator-copilot (sonnet) from architecture: simplification decided by the founder ([`2026-12-03-simplification-of-the-agent-system`](../architecture/decisions/2026-12-03-simplification-of-the-agent-system.md)): owner enabling to platform (enabling is an activity of the platform).

## Log

- 2026-12-03, author / iso12207-gaps (opus): done by `cocreiamo/.github` pull request 75: `mise run metrics:report` (deployment frequency, change lead time, change failure rate, failed deployment recovery time, rework rate, rejected verdicts, cost per work item; each a requirement, on the ISO/IEC/IEEE 15939 model, the delivery measures under the DORA names), and the append-only series `metrics/series.csv`, written weekly by `.github/workflows/metrics-series.yml`. Follow-ups, `future`: [charts on the status site](2026-12-03-charts-over-time-on-the-status-site-from-the-metrics-series.md), [the series in Anima's observability](2026-12-03-the-metrics-series-also-enters-anima-observability.md), [the assistant sends only out-of-threshold measures](2026-12-03-the-assistant-sends-only-out-of-threshold-measures.md).
