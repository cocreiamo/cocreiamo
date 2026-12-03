---
id: "2026-12-03-one-file-per-requirement"
date: "2026-12-03"
decided: "Requirements are one file per requirement, everywhere; stakeholder requirements (the level of ISO/IEC/IEEE 29148) live in architecture."
words: "non è meglio un file per requisito"
supersedes: none
applied_in:
  - "strategy/operating-model.md"
recorded_by: copilot
---

The words were said in Italian on 2026-12-03, as a question; the coordinator confirmed and the founder approved. Anything beyond the quoted words is relayed, not verbatim.

## Context

Requirements were kept in large files (for example `requirements/shared.sysml`).

## Decision

One file per requirement in every repository. Reasons: smaller diffs; `touches` of a work item can name one requirement; parallel work does not conflict; a work item links one file. Stakeholder requirements (the 29148 stakeholder level) live in architecture; the levels below stay with the product or repository that satisfies them.

## Consequences

The large requirement files are split; checks and links read a directory of requirement files.

## Undo

Merge files again by a new decision.
