---
id: "2026-12-06-29148-gap-a-baseline-of-the-requirements-and-change-control"
scope: architecture
title: "29148 gap: a baseline of the requirements and change control"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: author / architecture-profile-29148 from cocreiamo
priority: normal
created: "2026-12-06"
satisfies:
  [
    requirementChangeIsAssessedApprovedAndBaselined,
    validationScopeIsTheBaselinedStakeholderRequirements,
  ]
links:
  - "work/2026-12-06-compliance-profile-29148-2018.md"
  - "shared/requirements/requirements-model.md"
  - "architecture/decisions/"
  - "architecture/model/stakeholder/"
value: 3
time-criticality: 1
risk-reduction: 3
size: 3
---

# 29148 gap: a baseline of the requirements and change control

## Description

Gap of the profile of ISO/IEC/IEEE 29148:2018, clauses 6.5.3, 6.6.2: [`compliance/README.md`](../architecture/compliance/README.md).

The requirements are in git, but no set of them is named as the approved baseline, and a change to a requirement has no recorded impact assessment before the approval. The founder's yes on a pull request is the only control.

Do: Define a baseline of the requirements as a tag or a record that the founder's yes creates (which requirements, which commit), require a change to a baselined requirement to be a change request that states which requirements, work items and verifications it touches (the impact), and show the baseline in the view.

Done when: A baseline of the stakeholder requirements exists, fixed by the founder's yes, and a change to a baselined requirement without an impact statement is refused by a check.

Closure: the skill `specifying-requirements`, the rules of the requirements model and the checker that the parallel lane of the plan of 2026-12-06 builds. This record is done when those exist, the check runs on the models named below, and the work record of that lane names this one.

## Log

- 2026-12-06, author / architecture-profile-29148 from cocreiamo: opened with the profile `model/compliance/iso-iec-ieee-29148-2018/`.
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: the founder wants minimal requirements; the 29148 gap is not pursued), founder's approval of 2026-12-12 («si per tutto come consigli»).
