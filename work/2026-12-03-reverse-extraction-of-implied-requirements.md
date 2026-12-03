---
id: "2026-12-03-reverse-extraction-of-implied-requirements"
scope: architecture
title: "Reverse extraction of the requirements that are implied and not written"
type: work-item
state: future
owner: founder
author: coordinator
priority: low
created: "2026-12-03"
satisfies: [conformanceByProfile]
links:
  - "work/2026-12-03-epic-migration-to-the-operating-model.md"
  - "work/2026-12-03-compliance-profile-12207-2026.md"
  - "compliance/README.md"
  - "shared/requirements/traceability.sysml"
---

# Reverse extraction of the requirements that are implied and not written

## Description

Owned by the founder with the copilot. The founder's words: «e poi potremo estrapolare requisiti sysml a ritroso non esistenti da ciò che è stato fatto per vedere livello compliance».

From what already exists (the rules of the skills, the checks, the tests and the records: decisions, work, learnings, postmortems) derive the requirements that the organization already meets without having written them, as SysML requirements of `model/`, one file each, each with its source (`@Source`: the decision, the stakeholder requirement or, once the profile exists, the clause it meets). Then compare them with the requirements of the compliance model: a clause with no such requirement behind it is a gap, a clause with one is evidence. The result is the measure of the level of compliance, and the matrix (`mise run model:matrix`) shows it.

Done when, for the standard whose profile is written first (ISO/IEC/IEEE 12207:2026), every skill rule and check of `.github` is either behind a requirement of the model or recorded as not needing one, and every applicable clause shows evidence or a gap with a work item.

This item starts when the profile of [`2026-12-03-compliance-profile-12207-2026`](2026-12-03-compliance-profile-12207-2026.md) has its first clauses; it does not change a rule (a rule that a gap needs is a work item of the platform).

## Log

- 2026-12-03, coordinator-copilot (sonnet) from architecture: created from the founder's words on the migration plan.
