---
id: "2026-12-04-the-old-adr-0011-is-reused-for-the-anima-restart"
date: "2026-12-04"
decided: "The parts of the old ADR 0011 of anima that fit are kept for the restart: context = schema, aggregate = table, entity = <aggregate>_<name>, value objects as DOMAIN, ENUM or TYPE, invariants as constraints, commands = procedures, reads = views, a kernel schema, uuid v7 identities and integer versions, a fixed file order, and guardrails. Cross-context access is only on what the other context has published, never on its tables. The founder wants as much reuse as possible and stays purist."
words: 'ok "Consiglio di tenere il GRANT, ma solo verso ciò che l''altro contesto ha pubblicato." cerchiamo quanto possibile, restiamo puristi.'
supersedes: none
alternatives:
  - "Drop the old ADR 0011 and start from nothing: not chosen, the founder wants to reuse as much as possible."
  - "Grants between contexts on tables: not chosen, only on what the other context published."
applied_in:
  - "strategy/principles.md"
recorded_by: copilot
---

## What is decided

Kept from the old ADR 0011, to become requirements when the founder starts the anima requirements: context = schema; aggregate = table; entity = `<aggregate>_<name>`; value objects as DOMAIN, ENUM or composite TYPE; invariants as constraints; commands = procedures; reads = views; a `kernel` schema; uuid v7 identities and integer versions; a fixed file order; guardrails.

Cross-context access goes only to the views and procedures the other context published, its API, never to its tables.

Still pending explanation to the founder: one owner role per context (approved in [`every-database-has-queries-and-commands-schemas`](2026-12-04-every-database-has-queries-and-commands-schemas.md)).
