---
id: "2026-12-04-unused-repositories-are-archived-and-the-updates-app-mirrors-the-client-sites"
date: "2026-12-04"
decided: "The repositories no part of the monorepo uses are archived now; the repository of the old product imports and the one of the personal site are archived once their content publishes from the private monorepo. The App that proposes updates also writes the client sites' repositories from the private monorepo, with no App of its own."
words: "«si ok» to «Archiviamo anima-installations e pg_workflow-old? … Archiviamo anche rogita e [mellow-river]-www, quando il sito pubblicherà dal privato?»; «questo è overkill» to a dedicated App for the mirror, then «si ti dico si a tutto»."
supersedes: none
authorises: []
scope: ""
alternatives:
  - "Delete the unused repositories: not chosen, archiving keeps them readable and can be undone."
  - "A dedicated App for the mirror: not chosen by the founder («overkill»)."
applied_in:
  - "infrastructure/configured-by-hand.yaml"
  - "infrastructure/source-control/environments.tf"
recorded_by: copilot
---

## Context

The inventory of loose ends of 2026-12-04 found repositories with no reference from the monorepo, and the private monorepo needs to write the repositories its host deploys the client sites from.

## Decision

Archived on 2026-12-04: `anima-installations`, `pg_workflow-old`. To archive after their content publishes from the private monorepo: `rogita`, `mellow-river-www`. The installation of the App that proposes updates was widened by hand to the private monorepo and the client sites' repositories; its key reaches the Environment `client-sites` of the private monorepo, which only main enters.

## Consequences

Archived repositories are read only and can be unarchived. The mirror writes workflow files, which is why its key sits in an Environment only main enters.

In the founder's quoted words, the name of the personal site is replaced by its codename in square brackets (decision of 2026-12-09: the personal site is a tenant like the others).
