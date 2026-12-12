---
id: "2026-12-06-first-activation-and-feedback-lines"
scope: architecture
title: "First activation line and first summary of user feedback"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: author / close-the-12207-profile (opus)
priority: low
created: "2026-12-06"
satisfies: [conformanceByProfile]
links:
  - "work/2026-12-03-analysis-assumptions-validation-criteria-and-activation.md"
  - "strategy/life-cycle-records.md"
value: 2
time-criticality: 1
risk-reduction: 1
size: 1
---

# First activation line and first summary of user feedback

## Description

Clauses 6.4.10 (d, g) and 6.4.11 (a) of the profile of ISO/IEC/IEEE 12207:2026. The rules are written (`skills/releasing-a-component/SKILL.md`, rule 12; `skills/recording-decisions/SKILL.md`, rule 15; the work record template). What is missing is the first evidence: the closing Log line of a change that is applied or released with the run, the digest and the first check that passed, and the founder's aggregated summary of feedback in the work item or release that it validates. Done when one of each exists in git.

Condition to start: the first apply or release that follows the rule, and the first feedback of users on a released thing; neither exists before.

## Log

- 2026-12-06, author / close-the-12207-profile (opus): opened as the part of a gap of the 12207 profile that can be done only once the thing it needs exists. Until it is done, `conformanceByProfile` stays unsatisfied for the clauses named.
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: the founder wants minimal requirements), founder's approval of 2026-12-12 («si per tutto come consigli»).
