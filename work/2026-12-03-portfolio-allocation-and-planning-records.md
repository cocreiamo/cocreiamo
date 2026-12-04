---
id: "2026-12-03-portfolio-allocation-and-planning-records"
scope: architecture
title: "ISO 12207 gap: allocation of resources and planning criteria"
type: work-item
state: done
owner: founder
author: author / architecture-profile-12207 (sonnet)
priority: low
created: "2026-12-03"
satisfies: [conformanceByProfile]
links:
  - "work/2026-12-03-compliance-profile-12207-2026.md"
  - "portfolio/README.md"
  - "decisions/2026-12-03-cocreiamo-is-a-portfolio-of-vertical-businesses-on-one-platform.md"
  - "decisions/2026-11-28-charter-budget-raised.md"
---

# ISO 12207 gap: allocation of resources and planning criteria

## Description

Gap of the profile of ISO/IEC/IEEE 12207:2026, clauses 6.2.3 (c, f, g) and 6.3.1 (c, d): [`compliance/README.md`](../architecture/compliance/README.md).

`portfolio/` has only a README: no record says which resources a vertical receives, and none redirects, ends or closes a project. Epics and projects do not record their performance criteria or the resources committed to them outside the budget decisions.

Do: define one small record form for an allocation (what, how much, until when, the decision that grants it) and one for a redirection or closure, in `portfolio/`; add to the epic form the performance criteria and the committed resources.

Done when `portfolio/` has the forms and the first vertical to receive resources has its record.

## Log

- 2026-12-03, author / architecture-profile-12207 (sonnet): opened with the profile `model/compliance/iso-iec-ieee-12207-2026/`.
- 2026-12-03, author / iso12207-gaps (opus): done. The epic file takes three sections (performance criteria, allocation, closure) in [`portfolio/README.md`](../architecture/portfolio/README.md); an allocation, a redirection and a closure are lines of the epic, not records of their own. No vertical has received resources yet, so no epic carries an allocation line; the first one is written with the first allocation.
