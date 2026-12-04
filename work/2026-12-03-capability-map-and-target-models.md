---
id: "2026-12-03-capability-map-and-target-models"
scope: architecture
title: "ISO 12207 gap: capability map and models of the target platform"
type: work-item
state: done
owner: founder
author: author / architecture-profile-12207 (sonnet)
priority: normal
created: "2026-12-03"
closed: "2026-12-04"
satisfies: [conformanceByProfile]
links:
  - "work/2026-12-03-compliance-profile-12207-2026.md"
  - "capabilities/README.md"
  - "strategy/gap-analysis.md"
  - "strategy/vision.md"
---

# ISO 12207 gap: capability map and models of the target platform

## Description

Gap of the profile of ISO/IEC/IEEE 12207:2026, clauses 6.4.1 (d, e, g) and 6.4.4 (e, f, g): [`compliance/README.md`](../architecture/compliance/README.md).

`capabilities/` has only a README. The decision on the capability map ([`the vision text is the target`](../architecture/decisions/2026-12-03-the-vision-text-is-the-target-contradictions-are-resolved-one-by-one.md), contradiction C28) asks for one map, one row per capability with a neutral name, the provider today and the provider tomorrow. Without it the alternatives considered for a solution class are not linked to the problem they answer, and the views and models of the target platform are prose.

Do: write the map in the order Rogita needs the capabilities; link each row to the decision that chose its provider; link the problem statements of `strategy/gap-analysis.md` to the decisions that answer them; add the first view of the target platform as a model.

Done when the map has its first rows and each row traces to a decision.

## Log

- 2026-12-03, author / architecture-profile-12207 (sonnet): opened with the profile `model/compliance/iso-iec-ieee-12207-2026/`.
- 2026-12-04, author / close-the-12207-profile (sonnet): done by its own condition. [`capabilities/README.md`](../architecture/capabilities/README.md) has its first nine rows, in the order that Rogita needs the capabilities, and every row names the decision that establishes it in a new column; the problem statements of [`strategy/gap-analysis.md`](../architecture/strategy/gap-analysis.md) already link each contradiction to the decision that closed it. Not done: the first view of the target platform as a SysML model. It would repeat the map in a second home; it is written when the first view that the map cannot give is needed, and clause 6.4.4 of the profile says so.
