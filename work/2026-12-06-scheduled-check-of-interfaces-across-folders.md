---
id: "2026-12-06-scheduled-check-of-interfaces-across-folders"
scope: architecture
title: "Check on a schedule the interfaces that two folders share"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: author / close-the-12207-profile (opus)
priority: low
created: "2026-12-06"
satisfies: [conformanceByProfile]
links:
  - "work/2026-12-03-record-integration-anomalies-and-interface-checks.md"
  - "decisions/2026-12-04-the-founder-answers-the-open-questions-of-the-12207-gaps.md"
value: 1
time-criticality: 1
risk-reduction: 3
size: 3
---

# Check on a schedule the interfaces that two folders share

## Description

Clause 6.4.8 of the profile of ISO/IEC/IEEE 12207:2026. The record of an anomaly is done (`integration`, the section Interface, `anIntegrationAnomalyNamesItsInterface`). Remains: a file `model/interfaces.toml` in a consumer folder that lists the interfaces it depends on, each with its provider and the commit it pins; a scheduled workflow of the platform that runs the provider's contract tests against the pin and against the default branch and opens a problem report with `integration` when they differ (one job a day, `skills/verifying-hosted-first/SKILL.md`); and the requirement, verification and companion of it. Done when a deliberately broken interface of a scratch folder opens a record.

Condition to start: the first interface that two folders share exists; the founder decided on 2026-12-04 that the workflow waits for it.

## Log

- 2026-12-06, author / close-the-12207-profile (opus): opened as the part of a gap of the 12207 profile that can be done only once the thing it needs exists. Until it is done, `conformanceByProfile` stays unsatisfied for the clauses named.
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (dropped, superseded), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. The monorepo and catalog-info.yaml map with .github/workflows/interfaces.yml and shared/tools/src/lib/interfaces-check.ts replace model/interfaces.toml with pins; record-on-failure folds into 2026-12-09-a-failed-scheduled-run-opens-no-work-record.
