---
id: "2026-12-06-checks-of-the-design-place"
scope: architecture
title: "Check the allocation of requirements to the design of a folder"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: author / close-the-12207-profile (opus)
priority: low
created: "2026-12-06"
satisfies: [conformanceByProfile]
links:
  - "work/2026-12-03-give-every-repository-a-place-for-design.md"
value: 1
time-criticality: 1
risk-reduction: 2
size: 3
---

# Check the allocation of requirements to the design of a folder

## Description

Clause 6.4.5 (b, h) of the profile of ISO/IEC/IEEE 12207:2026. The convention is written (`model/design/` of a folder that has a design, one SysML file per element, `satisfy <requirement> by <element>;`) and the metamodel has a row for the design element. Three checks remain, each a requirement with its verification and its `_detects_violation` companion, added to `mise run requirements:trace`: every requirement of a folder that has `model/design/` is satisfied by at least one element (a list of exceptions with reasons); every element satisfies at least one requirement; every element names its ADR, skill or decision. The check is off in a folder until it creates `model/design/`; the first is `infrastructure`, whose ADRs are the design. The trace tool is changed together with the requirements model, which another change owns.

Condition to start: the first `model/design/` is created, and the requirements model of `shared/requirements/requirements-model.md` is free of the change in progress that rewrites it.

## Log

- 2026-12-06, author / close-the-12207-profile (opus): opened as the part of a gap of the 12207 profile that can be done only once the thing it needs exists. Until it is done, `conformanceByProfile` stays unsatisfied for the clauses named.
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: the founder wants minimal requirements), founder's approval of 2026-12-12 («si per tutto come consigli»).
