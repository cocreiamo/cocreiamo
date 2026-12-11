---
id: "2026-12-03-monorepo-requirements-in-one-place"
scope: architecture
title: "Monorepo: requirements in the same place and form in every folder"
type: work-item
state: open
owner: platform
author: copilot / monorepo-whole (opus)
priority: normal
created: "2026-12-03"
satisfies: none
satisfies-reason: "The requirement is the one-monorepo target of the founder's decision; no requirement names this cleanup yet."
links:
  - "decisions/2026-12-03-the-target-is-one-public-monorepo-and-one-private-monorepo.md"
touches:
  - "architecture/model/"
  - "services/"
value: 3
time-criticality: 3
risk-reduction: 2
size: 5
---

# Monorepo: requirements in the same place and form in every folder

## Description

Every folder keeps its requirements in `<folder>/requirements/`: move `services/*/model/requirements` and the requirement files of `architecture/model/`; the compliance profiles stay in `architecture/model/compliance` where the design says.

Why it is not in the pull request that tidies the tree: Risky now: the model files import each other by package name and the check tasks assemble the model from fixed paths (`model/assemble`, `mise-tasks/model/check`, `architecture/mise-tasks/model/model_sources.py`, the `generate` scripts, `sysml-pilot` caches keyed on `requirements/**`). Move one folder per pull request and run its `model:check` and `generate:check` after each move.

Acceptance: `mise run check` at the root is green after the change, and no reference to the old place is left.

## Log

- 2026-12-03, copilot / monorepo-whole (opus): opened by the cleanup pull request of the monorepo; the safe part of the list was done there, this part is left for the reason above.
