---
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: platform / readiness-report (none) from shared
created: "2026-12-09"
priority: high
source: readiness-report
satisfies: none
satisfies-reason: "a standing report: it gathers the counts of the gaps and satisfies no requirement by itself"
outcome: record
---

# The weekly readiness report

## Description

One record, updated each week by the readiness workflow: every count that may only fall, the blockers that hold, and whether the freeze is on (skills/keeping-readiness/SKILL.md). Counts only. A gap leaves it when its count reaches zero.

## Readiness report of 2026-12-10

Freeze: ON, stabilisation only. Blockers open: 7.

## Blockers

- scheduled-run-red-over-two-days: Audit log
- scheduled-run-red-over-two-days: Backup
- scheduled-run-red-over-two-days: Weekly
- restore-drill-failed: Backup
- commit-moment-over-budget: above 300 s
- shrink-only-count-grew: dead-links 278 to 315
- shrink-only-count-grew: scheduled-failures/failed-recent 16 to 18

## Counts that may only fall

| Count                                 | Severity | Now |
| ------------------------------------- | -------- | --- |
| list/anima/unframed                   | minor    | 3   |
| list/architecture/inspections-pending | minor    | 206 |
| list/architecture/unframed            | minor    | 200 |
| list/infrastructure/pending           | minor    | 21  |
| list/services/build-cache/pending     | minor    | 0   |
| list/services/sites/pending           | minor    | 0   |
| list/services/status/pending          | minor    | 0   |
| list/shared/inspections-pending       | minor    | 0   |
| list/shared/unframed                  | minor    | 11  |
| list/shared/pending                   | minor    | 146 |
| unsatisfied-requirements/anima        | minor    | 35  |
| unsatisfied-requirements/architecture | minor    | 206 |
| scheduled-failures/failed-recent      | major    | 18  |
| scheduled-failures/red-over-limit     | major    | 3   |
| old-branches                          | major    | 1   |
| dead-links                            | major    | 315 |
| scorecard/gaps                        | minor    | 6   |
| checklist/aws-serverless-lens         | minor    | 6   |
| checklist/best-practices-badge        | minor    | 69  |
| checklist/cis-controls-v8-ig1         | minor    | 49  |
| checklist/cra                         | minor    | 48  |
| checklist/dora                        | minor    | 8   |
| checklist/finops-framework            | minor    | 25  |
| checklist/gdpr                        | minor    | 34  |
| checklist/internet-nl-and-observatory | minor    | 90  |
| checklist/iso-27001-annex-a           | minor    | 55  |
| checklist/nis2                        | minor    | 20  |
| checklist/nist-ssdf                   | minor    | 29  |
| checklist/osps-baseline               | minor    | 24  |
| checklist/owasp-asvs                  | minor    | 345 |
| checklist/scorecard                   | minor    | 8   |
| checklist/slsa                        | minor    | 4   |
| checklist/sre-error-budget            | minor    | 2   |
| checklist/sre-readiness               | minor    | 11  |
| checklist/wcag-2.2-aa-eaa             | minor    | 67  |
| checklist/wordpress-hardening         | minor    | 42  |

## Frameworks

| Framework                   | Items | Unmet | By exception |
| --------------------------- | ----- | ----- | ------------ |
| aws-serverless-lens         | 10    | 6     | 0            |
| best-practices-badge        | 127   | 69    | 0            |
| cis-controls-v8-ig1         | 56    | 49    | 0            |
| cra                         | 52    | 48    | 0            |
| dora                        | 34    | 8     | 0            |
| finops-framework            | 25    | 25    | 0            |
| gdpr                        | 35    | 34    | 0            |
| internet-nl-and-observatory | 90    | 90    | 0            |
| iso-27001-annex-a           | 93    | 55    | 0            |
| nis2                        | 25    | 20    | 0            |
| nist-ssdf                   | 42    | 29    | 0            |
| osps-baseline               | 64    | 24    | 0            |
| owasp-asvs                  | 345   | 345   | 0            |
| scorecard                   | 20    | 8     | 4            |
| slsa                        | 8     | 4     | 0            |
| sre-error-budget            | 9     | 2     | 0            |
| sre-readiness               | 24    | 11    | 0            |
| wcag-2.2-aa-eaa             | 67    | 67    | 0            |
| wordpress-hardening         | 42    | 42    | 0            |

Scorecard score (information, never a target): 5.7.

## Log

- 2026-12-09, platform / readiness-report (none): the weekly report, 6 blocker(s).
- 2026-12-09, platform / readiness-report (none): the weekly report, 6 blocker(s).
- 2026-12-09, platform / readiness-report (none): the weekly report, 6 blocker(s).
- 2026-12-10, platform / readiness-report (none): the weekly report, 7 blocker(s).
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: the founder cut the documentation and governance backlog to what is needed now), founder's approval of 2026-12-12 («si per tutto come consigli»).
