---
id: "2026-12-06-29148-gap-assumptions-are-recorded-and-validated"
scope: architecture
title: "29148 gap: assumptions are recorded and validated"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: author / architecture-profile-29148 from cocreiamo
priority: normal
created: "2026-12-06"
satisfies:
  [requirementLanguageAndAssumptions, softwareRequirementsContentIsKept]
links:
  - "work/2026-12-06-compliance-profile-29148-2018.md"
  - "shared/requirements/requirements-model.md"
  - "shared/requirements/traceability.sysml"
value: 2
time-criticality: 1
risk-reduction: 3
size: 3
---

# 29148 gap: assumptions are recorded and validated

## Description

Gap of the profile of ISO/IEC/IEEE 29148:2018, clauses 5.2.7, 9.6 (assumptions and dependencies): [`compliance/README.md`](../architecture/compliance/README.md).

An assumption made about a requirement is written nowhere in the model, so it is neither seen nor validated, and a change that makes it false is not found.

Do: Give the requirements model a place for an assumption: its text, the requirement or requirements it supports, who validated it and when, and the status (open, validated, false). Check that an assumption has a validator and that an open one is listed.

Done when: An assumption is a record of the model that names its requirements, and the check lists the open ones and fails on one that has no validator.

Closure: the skill `specifying-requirements`, the rules of the requirements model and the checker that the parallel lane of the plan of 2026-12-06 builds. This record is done when those exist, the check runs on the models named below, and the work record of that lane names this one.

## Log

- 2026-12-06, author / architecture-profile-29148 from cocreiamo: opened with the profile `model/compliance/iso-iec-ieee-29148-2018/`.
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: the founder wants minimal requirements; the 29148 gap is not pursued), founder's approval of 2026-12-12 («si per tutto come consigli»).
