---
id: "2026-12-09-anima-stays-frozen-and-what-is-learned-becomes-unsatisfied-requirements"
date: "2026-12-09"
decided: "Anima stays frozen as a product: no code and no release. What is learned about Anima is written as requirements now, left proposed and unsatisfied on purpose, to be built later."
words: "«anima-requirements è da recuperare. nel senso, anima come prodotto che soddisfa i requisiti -> fermo congelato. ma man mano che capiamo cose di anima diventano requisiti per dopo. per ora quindi non soddisfatti.»"
supersedes: none
authorises: []
scope: ""
alternatives:
  - "Restart building Anima from the requirements: not chosen, the product is frozen and nothing builds it."
  - "Keep what is learned only in notes and decisions: not chosen, a note is not checked and is lost, a requirement is traced to its concern and checked as a set."
  - "Mark the requirements satisfied by the skeleton part: not chosen, a satisfy line would claim a product that does not exist."
applied_in:
  - "anima/requirements/anima.sysml"
  - "anima/requirements/concerns/tenants-start-fast-on-a-standard-instance.sysml"
  - "anima/requirements/unframed.toml"
  - "anima/mise.toml"
recorded_by: copilot
---

## Context

The requirements of Anima were written on 2026-12-04 from the founder's decisions of that day. They claimed a satisfying part, which does not exist.

## Decision

1. Anima is not built and not released.
2. Each thing learned about Anima becomes a requirement with the status `proposed`, framing a concern of the model.
3. No requirement of `anima/` has a `satisfy` line or a verification record: they are unsatisfied until the founder unfreezes the product.

## Consequences

The requirements keep the knowledge and are checked as a set; a later restart starts from them.
