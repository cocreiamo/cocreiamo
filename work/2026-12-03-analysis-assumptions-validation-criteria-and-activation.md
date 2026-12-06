---
id: "2026-12-03-analysis-assumptions-validation-criteria-and-activation"
scope: architecture
title: "ISO 12207 gap: analysis records, validation criteria and activation records"
type: work-item
state: done
owner: founder
author: author / architecture-profile-12207 (sonnet)
priority: low
created: "2026-12-03"
closed: "2026-12-06"
satisfies: [conformanceByProfile]
links:
  - "work/2026-12-03-compliance-profile-12207-2026.md"
  - "decisions/2026-11-29-the-adopters-trial-gates-a-release.md"
  - "decisions/2026-11-28-hosted-first-verification.md"
  - "strategy/stakeholders.md"
---

# ISO 12207 gap: analysis records, validation criteria and activation records

## Description

Gap of the profile of ISO/IEC/IEEE 12207:2026, clauses 6.4.6 (b, e), 6.4.10 (d, g) and 6.4.11 (a): [`compliance/README.md`](../architecture/compliance/README.md).

Analyses are made inside decisions but their assumptions and results are not recorded as such, and an analysis does not trace to the need it serves. A release shows that the pipeline succeeded but no record says that the installed system was activated and could do its job. Validation is done by the users, informally and never per client (founder, 2026-12-03): the evidence is the founder's short summary of the feedback received, aggregated and without names, written in the work item or the release that it validates.

Do: add to the decision form a place for assumptions and results of an analysis (with the shared repository); add a short activation record to the deploy step (the digest, the time, the first check that passed); state the acceptance of the work items, and add to the work item and the release a place for the founder's summary of the feedback; no per-client record and no list of users in git.

Done when a decision with an analysis carries its assumptions, a deploy leaves an activation record and the criteria are written.

## Log

- 2026-12-03, author / architecture-profile-12207 (sonnet): opened with the profile `model/compliance/iso-iec-ieee-12207-2026/`.
- 2026-12-03, author / iso12207-gaps (opus): partly done. The forms are written without a new record type in [`strategy/life-cycle-records.md`](../architecture/strategy/life-cycle-records.md): an `## Analysis` section for assumptions and results, the founder's aggregated summary as a line of the Log for validation, and a line of the closing Log with the run, the digest and the first check for activation. Left open for two reasons: the decision template belongs to `cocreiamo/.github` and does not yet carry the section, and the first activation line appears at the first deploy that follows.
- 2026-12-04, author / close-the-12207-profile (sonnet): left open, for two reasons. (1) The decision template, with a place for the assumptions and the result of an analysis, is in `shared/references/templates/`, which another change owns; until it carries the section, the form is the `## Analysis` section of [`strategy/life-cycle-records.md`](../architecture/strategy/life-cycle-records.md). (2) The first activation line appears at the first deploy that follows. The criteria of validation are written there; the founder's summary of feedback is a line of the Log, none yet.
- 2026-12-06, author / close-the-12207-profile (opus): done, with the rest split. The decision template carries the `## Analysis` section (`shared/references/templates/decision.md`, rule 15 of `skills/recording-decisions/SKILL.md`); the work record template carries the founder's aggregated feedback line, with no per-client record; the activation line is rule 12 of `skills/releasing-a-component/SKILL.md`; the criteria of acceptance and validation are in [`strategy/life-cycle-records.md`](../architecture/strategy/life-cycle-records.md). The first activation line and the first summary of feedback can exist only after a deploy and a use that follow: [`first-activation-and-feedback-lines`](2026-12-06-first-activation-and-feedback-lines.md), `future`. Until then `conformanceByProfile` stays unsatisfied for clauses 6.4.10 and 6.4.11.
