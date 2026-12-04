---
id: "2026-12-04-every-database-has-queries-and-commands-schemas"
date: "2026-12-04"
decided: "Every database has a schema called queries (the published read views) and a schema called commands (the published procedures): the API of the contexts, in the CQRS sense. Context schemas stay private. The gateway exposes only queries and commands, over OData, and cross-context GRANTs exist only on them. Each context has its own owner role, so the database itself enforces the boundary of the bounded context. All the anima design decisions of 2026-12-04 become requirements."
words: 'ogni database deve avere uno schema chiamato queries e un altro commands. mi raccomando tutte queste cose che diventino requisiti / si "Quindi è la versione purista: il confine del bounded context lo fa rispettare il database stesso"'
supersedes: none
alternatives:
  - "Cross-context GRANTs on the tables of another context: not chosen, the purist version is that the database enforces the boundary."
  - "Expose the context schemas through the gateway: not chosen, only queries and commands are exposed."
applied_in:
  - "shared/GLOSSARY.md"
recorded_by: copilot
---

## What is decided

- `queries` holds only views; `commands` holds only procedures.
- Context schemas are private; the gateway exposes only `queries` and `commands`, over OData ([record](2026-12-04-anima-is-api-first-through-one-gateway-over-odata.md)).
- Cross-context GRANTs only on objects of `queries` and `commands`.
- One owner role per context.

## Requirements

The decisions of 2026-12-04 on anima (vocabulary, API first, OData, reuse of ADR 0011, queries and commands) become requirements of anima. They live in `anima/requirements/` with the status proposed, written in another pull request; this record does not list them.
