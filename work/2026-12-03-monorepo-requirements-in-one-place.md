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

Every folder keeps its requirements in `<folder>/requirements/`: move `services/*/model/requirements` to `services/*/requirements/` and the requirement files of `architecture/model/` to `architecture/requirements/`, as `shared/requirements/` already is; the compliance profiles stay in `architecture/model/compliance` where the design says.

Why it is not in the pull request that tidies the tree: Risky now: the model files import each other by package name and the check assembles the model from fixed paths (the SysML check and export of `shared/tools/src/lib/sysml-check.ts` and `sysml-export.ts`, the generation of the names of the requirements, the pilot caches keyed on `requirements/**`). Move one folder per pull request and run its model check and `mise run generate` after each move.

Acceptance: `mise run check` at the root is green after the change, and no reference to the old place is left.

## Log

- 2026-12-03, copilot / monorepo-whole (opus): opened by the cleanup pull request of the monorepo; the safe part of the list was done there, this part is left for the reason above.
- 2026-12-12T00:00Z platform / backlog-cut-2 (sonnet) from cocreiamo: rewritten to today's vocabulary and files, founder's approval of 2026-12-12 («le cose da riscrivere riscrivile»); intent and acceptance unchanged. Python tasks named in the text no longer exist (no .py file is left).
