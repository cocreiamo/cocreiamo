---
id: "2026-12-04-anima-is-api-first-through-one-gateway-over-odata"
date: "2026-12-04"
decided: "The system of record is API first: every context is exposed and used only through its API, and an App reaches contexts, across databases, through one API gateway of the anima instance; no App reads a database directly. The protocol of the API is OData, and the founder does not go into more detail now."
words: "Tieni conto che il system of record è API first, quindi tutti i contesti li interpreti con API, li chiami con API, quindi le app possono utilizzare anche più contesti, database, eccetera. … Cioè c'è un API gateway / Ti dico già che useremo OData. Ma non scendiamo più nel dettaglio."
supersedes: none
alternatives:
  - "An App connects to a database directly: not chosen, the system of record is API first."
  - "A composition layer for every App: not chosen, the layer is optional and only where needed; an App may call several contexts through the gateway."
  - "Another API protocol: not chosen, the founder said OData."
applied_in:
  - "shared/GLOSSARY.md"
recorded_by: copilot
---

## What is decided

- Every context is exposed and used only through its API.
- **API gateway**: the single entry of an anima instance; it routes each call to the API of a context and applies identity and limits.
- The composition layer is optional: an App may call several contexts through the gateway, and a per-App composition layer exists only where needed.
- The API protocol is OData.

The schemas that make up the API are in [`every-database-has-queries-and-commands-schemas`](2026-12-04-every-database-has-queries-and-commands-schemas.md).
