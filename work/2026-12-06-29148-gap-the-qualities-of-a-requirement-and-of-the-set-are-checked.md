---
id: "2026-12-06-29148-gap-the-qualities-of-a-requirement-and-of-the-set-are-checked"
scope: architecture
title: "29148 gap: the qualities of a requirement and of the set are checked"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: author / architecture-profile-29148 from cocreiamo
priority: normal
created: "2026-12-06"
satisfies:
  [
    qualitiesOfOneRequirement,
    qualitiesOfTheSetOfRequirements,
    aRequirementIsWellFormed,
    systemRequirementsAreDefinedAndAnalysed,
    specificationsCarryTheirGeneralContent,
  ]
links:
  - "work/2026-12-06-compliance-profile-29148-2018.md"
  - "shared/requirements/requirement-text-avoids-vague-language.sysml"
  - "shared/mise-tasks/requirements/language_tool.py"
  - "architecture/mise.toml"
value: 3
time-criticality: 1
risk-reduction: 3
size: 8
---

# 29148 gap: the qualities of a requirement and of the set are checked

## Description

Gap of the profile of ISO/IEC/IEEE 29148:2018, clauses 5.2.4, 5.2.5, 5.2.6, 6.4 (analysis of the set), 9.2: [`compliance/README.md`](../architecture/compliance/README.md).

The language check reads each requirement and runs in shared but not on the model of architecture. Nothing checks the qualities that are not language (necessary, appropriate, feasible, correct) or the qualities of the set (complete against the concerns, consistent, no conflicts, no duplicates, the same term and unit throughout), and the defined terms are not listed.

Do: Give the reviewer a checklist of the nine qualities of one requirement and of the qualities of a set, in the skill. Add checks of the set: a requirement that repeats another, two requirements with the same threshold and different values, a term used with two meanings, a unit that differs, a placeholder, a concern with no requirement. Keep one list of the defined terms. Run the language check on the model of architecture too.

Done when: A review of a set of requirements applies the checklist, the checks of the set run in the check of every repository that has a model, the language check runs on the model of architecture, and a list of defined terms exists.

Closure: the skill `specifying-requirements`, the rules of the requirements model and the checker that the parallel lane of the plan of 2026-12-06 builds. This record is done when those exist, the check runs on the models named below, and the work record of that lane names this one.

## Log

- 2026-12-06, author / architecture-profile-29148 from cocreiamo: opened with the profile `model/compliance/iso-iec-ieee-29148-2018/`.
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: the founder wants minimal requirements; the 29148 gap is not pursued), founder's approval of 2026-12-12 («si per tutto come consigli»).
