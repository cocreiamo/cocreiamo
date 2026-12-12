---
id: "2026-12-06-29148-gap-two-levels-of-requirements-with-a-concern-traced-to-each"
scope: architecture
title: "29148 gap: two levels of requirements and a concern traced to each"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: author / architecture-profile-29148 from cocreiamo
priority: normal
created: "2026-12-06"
satisfies:
  [
    needsBecomeRequirementsAtEachLevel,
    requirementsApplyAtEveryLevelOfTheSystem,
    requirementsAreAllocatedToSystemElements,
  ]
links:
  - "work/2026-12-06-compliance-profile-29148-2018.md"
  - "architecture/model/stakeholder/"
  - "architecture/strategy/stakeholders.md"
  - "shared/requirements/requirements-model.md"
value: 5
time-criticality: 2
risk-reduction: 5
size: 8
---

# 29148 gap: two levels of requirements and a concern traced to each

## Description

Gap of the profile of ISO/IEC/IEEE 29148:2018, clauses 5.2.3, 5.3, 6.3 (outcome i), 6.4 (trace upward), 6.5.1: [`compliance/README.md`](../architecture/compliance/README.md).

The stakeholder requirements (model/stakeholder/) and the system requirements of the repositories are two levels that nothing links: a system requirement does not name the stakeholder requirement it derives from, and a stakeholder requirement does not name the concern of strategy/stakeholders.md that it serves. The requirements of an interface are not traced to both sides.

Do: State the two levels in the requirements model. Give a stakeholder requirement the concern it serves and a system requirement the stakeholder requirement it derives from (a source of kind stakeholder, which the library already has), and say what a system element requirement is. Check that every system requirement has such a parent and every concern that is confirmed has a requirement or a reason, and that an interface requirement names both parts.

Done when: Every stakeholder requirement names its concern, every system requirement of shared, infrastructure and the services derives from a stakeholder requirement or a clause, and the check says which one does not.

Closure: the skill `specifying-requirements`, the rules of the requirements model and the checker that the parallel lane of the plan of 2026-12-06 builds. This record is done when those exist, the check runs on the models named below, and the work record of that lane names this one.

## Log

- 2026-12-06, author / architecture-profile-29148 from cocreiamo: opened with the profile `model/compliance/iso-iec-ieee-29148-2018/`.
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: the founder wants minimal requirements; the 29148 gap is not pursued), founder's approval of 2026-12-12 («si per tutto come consigli»).
