---
id: "2026-12-06-29148-future-the-requirements-of-the-product-at-both-levels-and-its-modes"
scope: architecture
title: "29148 future: the requirements of the product at both levels and its modes"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: author / architecture-profile-29148 from cocreiamo
priority: low
created: "2026-12-06"
satisfies:
  [softwareRequirementsContentIsKept, systemOperationalConceptIsWritten]
links:
  - "work/2026-12-06-compliance-profile-29148-2018.md"
  - "work/2026-12-06-29148-gap-operational-concepts-scenarios-and-states.md"
  - "work/2026-12-06-29148-gap-two-levels-of-requirements-with-a-concern-traced-to-each.md"
value: 20
time-criticality: 1
risk-reduction: 8
size: 20
---

# 29148 future: the requirements of the product at both levels and its modes

## Description

Gap of the profile of ISO/IEC/IEEE 29148:2018, clauses 9.6, 6.4, 5.3 and A, that only the product can close: the stakeholder and system requirements of the product (anima, the fork of PostgreSQL) at the two levels, its software requirements specification, its operational concept and its modes and states, and the requirements of its elements. The unsatisfied requirements are `softwareRequirementsContentIsKept` (for the product) and `systemOperationalConceptIsWritten` (for the product).

Condition to start: the founder unfreezes the product (decision of the founder, 2026-12-03: nothing of anima is touched until the monorepo is clean) and starts it again from its requirements.

State `future`: not started and not planned; it becomes `open` when its condition holds. When it starts, it uses the two levels, the operational concept, the assumptions and the attributes that the open gaps of the profile build ([`29148-gap-two-levels-of-requirements-with-a-concern-traced-to-each`](2026-12-06-29148-gap-two-levels-of-requirements-with-a-concern-traced-to-each.md), [`29148-gap-operational-concepts-scenarios-and-states`](2026-12-06-29148-gap-operational-concepts-scenarios-and-states.md)).

## Log

- 2026-12-06, author / architecture-profile-29148 from cocreiamo: opened with the profile `model/compliance/iso-iec-ieee-29148-2018/`; the product is frozen and nothing of it is read or changed.
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (dropped, superseded), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. Requirements of the anima fork of PostgreSQL withdrawn (decision 2026-12-11 the-requirements-of-anima-are-withdrawn)
