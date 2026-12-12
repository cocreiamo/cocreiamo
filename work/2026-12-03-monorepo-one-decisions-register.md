---
id: "2026-12-03-monorepo-one-decisions-register"
scope: architecture
title: "Monorepo: the ADRs of the folders join the one decisions register"
type: work-item
state: open
owner: platform
author: copilot / monorepo-whole (opus)
priority: high
created: "2026-12-03"
satisfies: none
satisfies-reason: "The requirement is the one-monorepo target of the founder's decision; no requirement names this cleanup yet."
links:
  - "decisions/2026-12-03-the-target-is-one-public-monorepo-and-one-private-monorepo.md"
touches:
  - "architecture/decisions/"
  - "infrastructure/docs/adr/"
  - "architecture/decisions/"
  - "services/"
value: 5
time-criticality: 5
risk-reduction: 3
size: 8
---

# Monorepo: one decisions register and one learnings folder

## Description

`architecture/decisions/` holds every decision: the ADRs of `infrastructure/docs/adr`, `services/*/docs/adr`, the `docs/decisions` of infrastructure and sites become records there with a `scope` field; their numbers stay as aliases so references (`ADR-0006`, `docs/adr/0015-...`) resolve, or the references are rewritten. `infrastructure/docs/learnings` moves to `architecture/learnings`.

Why it is not in the pull request that tidies the tree: Risky now: the ADR files are MADR documents checked by `adrs doctor` and linked by number from code comments, tests and ADR-to-ADR links; the decision records of architecture have a different template (`words`, `alternatives`, `recorded_by`) checked by `records:check`. Two formats cannot be merged by moving files: write the conversion (one script, tested), keep `adrs doctor` working per folder until the last ADR has moved, and rewrite references with a check that none is left dangling.

Acceptance: `mise run check` at the root is green after the change, and no reference to the old place is left.

## Progress (2026-12-04)

Done: the founder decisions of infrastructure and sites are in `architecture/decisions/`, and the learnings of infrastructure in `architecture/learnings/`. Left: the ADRs of `infrastructure/docs/adr` and `services/*/docs/adr`, which use their own numbering and the `adrs` tool.

## Log

- 2026-12-03, copilot / monorepo-whole (opus): opened by the cleanup pull request of the monorepo; the safe part of the list was done there, this part is left for the reason above.
- 2026-12-12T00:00Z platform / backlog-cut-2 (sonnet) from cocreiamo: done with the knowledge reorganization (PR #199); the record stays open for what that reorganization left, by the founder's decision of 2026-12-12.
