---
id: "2026-12-11-the-mirror-repository-of-anima-is-deleted"
date: "2026-12-11"
decided: "The GitHub repository cocreiamo/anima, the read-only Copybara mirror of anima/, is deleted. The code stops keeping it alive: no mirror and no import of pull requests for anima in copy.bara.sky, no Mirror workflow while no component has a mirror, no ruleset for it, no writer of the build cache for it. The repository itself is deleted by a person after the change merges."
words: "«eliminalo pure il repo anima»"
supersedes: none
authorises: []
scope: ""
alternatives:
  - "Keep the mirror and let it publish the empty skeleton: not chosen, a mirror of a product that restarts from scratch shows nothing and costs a scheduled run every hour."
  - "Archive the repository instead of deleting it: not chosen, the founder asked to delete it, and its history is the history of the monorepo folder."
  - "Remove the shared mirror tooling too (the Starlark functions, the tasks components:update-mirror and components:update-imports, the Environment mirror): not chosen, they serve any component that gets a public mirror again, and are kept until a decision removes them."
applied_in:
  - "shared/facts/copybara.cue and copy.bara.sky: the calls for anima removed"
  - ".github/pipeline/schedules.cue and .github/workflows/mirror.yml: the Mirror workflow removed"
  - "infrastructure/source-control/rules.tf: the ruleset mirror removed from the code, left on the platform until the repository goes"
  - "services/build-cache/writers.json: the writer cocreiamo/anima removed"
  - "infrastructure/architecture.toml, infrastructure/docs/architecture.md, infrastructure/configured-by-hand.yaml"
recorded_by: copilot
---

## Context

Since 2026-12-05 `cocreiamo/anima` was a read-only mirror of `anima/`, written every hour by Copybara. On 2026-12-11 the requirements of Anima were withdrawn and the product restarts from scratch (decision 2026-12-11-the-requirements-of-anima-are-withdrawn-and-anima-restarts-from-scratch).

## Decision

1. Nothing in the code writes, imports from, protects or trusts `cocreiamo/anima` any more.
2. The ruleset of the repository leaves the code with a `removed` block that does not destroy it: the plan does not try to delete or recreate anything, and the ruleset goes with the repository.
3. A person deletes the repository after this change merges; the deletion is recorded in `infrastructure/configured-by-hand.yaml`.

## Consequences

A component that needs a public mirror again adds its calls to `shared/facts/copybara.cue` and brings back the Mirror workflow with it in its matrix.
