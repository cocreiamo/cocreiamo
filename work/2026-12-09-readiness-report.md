---
type: work-item
state: open
owner: platform
author: platform / readiness-report (none) from shared
created: "2026-12-09"
priority: high
source: readiness-report
satisfies: none
satisfies-reason: "a standing report: it gathers the counts of the gaps and satisfies no requirement by itself"
outcome: record
value: 5
time-criticality: 5
risk-reduction: 3
size: 2
---

# The weekly readiness report

## Description

One record, updated each week by the readiness workflow: every count that may only fall, the blockers that hold, and whether the freeze is on (skills/keeping-readiness/SKILL.md). Counts only. A gap leaves it when its count reaches zero.

## Readiness report of 2026-12-09

Freeze: ON, stabilisation only. Blockers open: 6.

## Blockers

- scheduled-run-red-over-two-days: Audit log
- scheduled-run-red-over-two-days: Backup
- scheduled-run-red-over-two-days: Updates
- scheduled-run-red-over-two-days: Weekly
- restore-drill-failed: Backup
- commit-moment-over-budget: above 300 s

## Counts that may only fall

| Count                                 | Severity | Now |
| ------------------------------------- | -------- | --- |
| list/anima/unframed                   | minor    | 3   |
| list/architecture/unframed            | minor    | 200 |
| list/infrastructure/pending           | minor    | 21  |
| list/services/build-cache/pending     | minor    | 0   |
| list/services/sites/pending           | minor    | 0   |
| list/services/status/pending          | minor    | 0   |
| list/shared/unframed                  | minor    | 51  |
| list/shared/pending                   | minor    | 146 |
| unsatisfied-requirements/anima        | minor    | 35  |
| unsatisfied-requirements/architecture | minor    | 206 |
| scheduled-failures/failed-recent      | major    | 15  |
| scheduled-failures/red-over-limit     | major    | 4   |
| old-branches                          | major    | 21  |
| dead-links                            | major    | 246 |
| scorecard/gaps                        | minor    | 6   |
| checklist/aws-serverless-lens         | minor    | 6   |
| checklist/best-practices-badge        | minor    | 69  |
| checklist/dora                        | minor    | 8   |
| checklist/iso-27001-annex-a           | minor    | 55  |
| checklist/osps-baseline               | minor    | 24  |
| checklist/scorecard                   | minor    | 8   |
| checklist/slsa                        | minor    | 4   |
| checklist/sre-error-budget            | minor    | 2   |
| checklist/sre-readiness               | minor    | 11  |

## Frameworks

| Framework            | Items | Unmet | By exception |
| -------------------- | ----- | ----- | ------------ |
| aws-serverless-lens  | 10    | 6     | 0            |
| best-practices-badge | 127   | 69    | 0            |
| dora                 | 34    | 8     | 0            |
| iso-27001-annex-a    | 93    | 55    | 0            |
| osps-baseline        | 64    | 24    | 0            |
| scorecard            | 20    | 8     | 4            |
| slsa                 | 8     | 4     | 0            |
| sre-error-budget     | 9     | 2     | 0            |
| sre-readiness        | 24    | 11    | 0            |

Scorecard score (information, never a target): 5.7.

## Log

- 2026-12-09, platform / readiness-report (none): the weekly report, 6 blocker(s).
- 2026-12-09, platform / readiness-report (none): the weekly report, 6 blocker(s).
- 2026-12-09, platform / readiness-report (none): the weekly report, 6 blocker(s).
