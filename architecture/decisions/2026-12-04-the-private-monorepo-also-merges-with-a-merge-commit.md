---
id: "2026-12-04-the-private-monorepo-also-merges-with-a-merge-commit"
date: "2026-12-04"
decided: "The rule of the main branch of the private monorepo allows the merge commit beside the squash merge, so that a repository imported into it keeps its history; every other main rule stays squash only."
words: "«si come consigli» to «Tenere la storia dei siti dei clienti … nel solo repository privato permetto di far entrare le modifiche con tutta la loro storia. Consiglio sì.»"
supersedes: none
authorises: []
scope: ""
alternatives:
  - "Squash the import: not chosen, the history of each imported site would be one commit in the private monorepo and stay only in the old repository."
  - "Allow the merge commit everywhere: not chosen, only the private monorepo imports whole repositories."
applied_in:
  - "infrastructure/source-control/rules.tf"
recorded_by: copilot
---

## Context

The private monorepo imports the client sites with their whole history (decision of 2026-12-04, client tenants by client), and only a merge commit carries the imported commits into main.

## Decision

`cocreiamo-private-main` allows `squash` and `merge`. The test that every main rule is squash only names this one exception.

## Consequences

An import keeps its history; an ordinary change in the private monorepo is still squashed by choice of whoever merges it.
