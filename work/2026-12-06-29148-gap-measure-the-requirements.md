---
id: "2026-12-06-29148-gap-measure-the-requirements"
scope: architecture
title: "29148 gap: measure the requirements"
type: work-item
state: dropped
closed: "2026-12-12"
owner: platform
author: author / architecture-profile-29148 from cocreiamo
priority: low
created: "2026-12-06"
satisfies: [requirementsAreMeasured]
links:
  - "work/2026-12-06-compliance-profile-29148-2018.md"
  - "architecture/metrics/"
  - "shared/requirements/requirements-model.md"
value: 1
time-criticality: 1
risk-reduction: 1
size: 3
---

# 29148 gap: measure the requirements

## Description

Gap of the profile of ISO/IEC/IEEE 29148:2018, clauses 6.6.3: [`compliance/README.md`](../architecture/compliance/README.md).

The series of metrics measures the way of working. Nothing measures the requirements: how many by status, how often one changes, how many are traced and verified, how many open assumptions and unresolved placeholders remain.

Do: Add to the series the counts that the model can give: requirements by status and type, changes to requirements per period (from git), the share that is traced and verified, open assumptions and unresolved placeholders. It follows the status of the attributes record.

Done when: The series carries the measures of the requirements, they are added by a check and not by hand, and the status page may read them.

Closure: the skill `specifying-requirements`, the rules of the requirements model and the checker that the parallel lane of the plan of 2026-12-06 builds. This record is done when those exist, the check runs on the models named below, and the work record of that lane names this one.

## Log

- 2026-12-06, author / architecture-profile-29148 from cocreiamo: opened with the profile `model/compliance/iso-iec-ieee-29148-2018/`.
- 2026-12-12T00:00Z triage by platform / backlog-cut-2 (sonnet) from cocreiamo: closed (dropped, superseded: the founder wants minimal requirements; the 29148 gap is not pursued), founder's approval of 2026-12-12 («si per tutto come consigli»).
