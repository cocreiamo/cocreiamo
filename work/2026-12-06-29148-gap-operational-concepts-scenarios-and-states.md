---
id: "2026-12-06-29148-gap-operational-concepts-scenarios-and-states"
scope: architecture
title: "29148 gap: operational concepts, scenarios and states"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: author / architecture-profile-29148 from cocreiamo
priority: normal
created: "2026-12-06"
satisfies:
  [
    systemOperationalConceptIsWritten,
    businessOrMissionIsAnalysedBeforeRequirements,
    stakeholderRequirementsAreDefinedAndAgreed,
    systemRequirementsContentIsKept,
  ]
links:
  - "work/2026-12-06-compliance-profile-29148-2018.md"
  - "architecture/strategy/vision.md"
  - "architecture/strategy/operating-model.md"
  - "architecture/strategy/tenant-as-the-unit.md"
  - "architecture/runbooks/"
value: 5
time-criticality: 2
risk-reduction: 5
size: 8
---

# 29148 gap: operational concepts, scenarios and states

## Description

Gap of the profile of ISO/IEC/IEEE 29148:2018, clauses 6.2 (preliminary concepts), 6.3 (context of use), 6.4 (system description), 9.3, 9.4, 9.5, A: [`compliance/README.md`](../architecture/compliance/README.md).

No operational concept is written for the platform or for a tenant, there are no use cases or scenarios, and the modes and states of the system (a lot, a release, a tenant, an agent) are not modelled. The pieces are spread across the vision, the operating model, the tenant as the unit and the runbooks.

Do: Write the operational concept of the platform and of a tenant from those pieces: the situation, the reason for the change, the user classes, the use cases and scenarios, the modes of operation and the states with their transitions (as SysML states or use cases of the model, so that a requirement can name the scenario or state it serves), and the concepts of acquisition, deployment, support and retirement. A requirement may name the scenario it comes from.

Done when: An operational concept of the platform and of the tenant exists as records in the model, with scenarios and states, and the stakeholder and system requirement views cite them.

Closure: the skill `specifying-requirements`, the rules of the requirements model and the checker that the parallel lane of the plan of 2026-12-06 builds. This record is done when those exist, the check runs on the models named below, and the work record of that lane names this one.

## Log

- 2026-12-06, author / architecture-profile-29148 from cocreiamo: opened with the profile `model/compliance/iso-iec-ieee-29148-2018/`.
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: the founder wants minimal requirements; the 29148 gap is not pursued), founder's approval of 2026-12-12 («si per tutto come consigli»).
