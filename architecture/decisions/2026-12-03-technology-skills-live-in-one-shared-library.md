---
id: "2026-12-03-technology-skills-live-in-one-shared-library"
date: "2026-12-03"
decided: "Every technology skill lives in the one shared library (cocreiamo/.github), even if one product alone uses it; product-specific design skills (how anima designs its own parts) stay in the product."
words: "le skill tecnologiche, anche se usate in un solo prodotto devono essere di una libreria unica shared"
supersedes: none
applied_in:
  - "cocreiamo/.github: skills/"
recorded_by: copilot
---

The words were said in Italian on 2026-12-03.

## Context

Technology skills were kept in the repository that uses them when only one does. `2026-11-28-technology-skills-stay-material` says they load when the technology is touched and are not a layer of the agent; this stays true.

## Decision

A skill about a technology (a tool, a service, an API) is written once, in the shared library, whoever uses it. A skill about how a product designs its own parts is not a technology skill and stays in that product.

## Consequences

Technology skills now in a product repository move to `.github`. Loading on demand is unchanged.

## Undo

Move a skill back to its product by a new decision.
