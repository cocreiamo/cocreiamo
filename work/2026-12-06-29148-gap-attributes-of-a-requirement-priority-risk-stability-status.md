---
id: "2026-12-06-29148-gap-attributes-of-a-requirement-priority-risk-stability-status"
scope: architecture
title: "29148 gap: attributes of a requirement, priority, risk, stability and status"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: author / architecture-profile-29148 from cocreiamo
priority: normal
created: "2026-12-06"
satisfies: [requirementAttributesAreRecorded]
links:
  - "work/2026-12-06-compliance-profile-29148-2018.md"
  - "shared/requirements/traceability.sysml"
  - "shared/requirements/requirements-model.md"
  - "architecture/mise.toml"
value: 3
time-criticality: 1
risk-reduction: 3
size: 5
---

# 29148 gap: attributes of a requirement, priority, risk, stability and status

## Description

Gap of the profile of ISO/IEC/IEEE 29148:2018, clauses 5.2.8, 6.3 (outcome e), 9.4: [`compliance/README.md`](../architecture/compliance/README.md).

A requirement has no status (proposed, approved, baselined) and no stability. Priority exists only on a stakeholder requirement, risk only as an optional name, and architecture does not require rationale and type, which shared does.

Do: Add a status and a stability to the attributes of the library, require them with rationale and type (opt-in as shared does today) in architecture and in every repository, and write which values are allowed. Priority on the system requirements of a repository is decided here by the founder's yes: either it is allowed, or the stakeholder requirement carries it for those that derive from it.

Done when: Every requirement of architecture and of shared carries rationale, type and status, the check refuses a missing one, and the view shows them.

Closure: the skill `specifying-requirements`, the rules of the requirements model and the checker that the parallel lane of the plan of 2026-12-06 builds. This record is done when those exist, the check runs on the models named below, and the work record of that lane names this one.

## Log

- 2026-12-06, author / architecture-profile-29148 from cocreiamo: opened with the profile `model/compliance/iso-iec-ieee-29148-2018/`.
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: the founder wants minimal requirements; the 29148 gap is not pursued), founder's approval of 2026-12-12 («si per tutto come consigli»).
