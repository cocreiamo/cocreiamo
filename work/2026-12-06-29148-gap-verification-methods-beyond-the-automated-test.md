---
id: "2026-12-06-29148-gap-verification-methods-beyond-the-automated-test"
scope: architecture
title: "29148 gap: verification methods beyond the automated test"
type: work-item
state: done
closed: "2026-12-12"
owner: platform
author: author / architecture-profile-29148 from cocreiamo
priority: normal
created: "2026-12-06"
satisfies: [eachRequirementHasAMethodOfVerification]
links:
  - "work/2026-12-06-compliance-profile-29148-2018.md"
  - "shared/requirements/requirements-model.md"
  - "shared/requirements/every-requirement-verified.sysml"
value: 2
time-criticality: 1
risk-reduction: 2
size: 3
---

# 29148 gap: verification methods beyond the automated test

## Description

Gap of the profile of ISO/IEC/IEEE 29148:2018, clauses 6.5.2, 9.5 (verification): [`compliance/README.md`](../architecture/compliance/README.md).

Every requirement is verified, but the only method the model names is the automated test, so a requirement that is verified by looking at it (inspection), by calculation or reasoning (analysis) or by running it before the founder (demonstration) has no honest way to say so.

Do: Add the method to a verification (test, inspection, analysis, demonstration) with its evidence (where it is kept), allow a verification that is not a test only with that evidence, and show the method in the view.

Done when: Every verification names its method and, when it is not a test, the evidence; the check refuses one that has none.

Closure: the skill `specifying-requirements`, the rules of the requirements model and the checker that the parallel lane of the plan of 2026-12-06 builds. This record is done when those exist, the check runs on the models named below, and the work record of that lane names this one.

## Log

- 2026-12-06, author / architecture-profile-29148 from cocreiamo: opened with the profile `model/compliance/iso-iec-ieee-29148-2018/`.
- 2026-12-12T00:00Z triage by platform / backlog-triage (sonnet) from cocreiamo: closed (done), founder's request of 2026-12-12 to triage the backlog honestly after the pivot. Rule 20 of shared/requirements/requirements-model.md, a-verification-that-is-not-a-test-has-a-record.sysml, set-tool.ts and shared/requirements/records/
