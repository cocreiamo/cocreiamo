---
id: "2026-12-03-monorepo-one-backlog-with-a-scope"
title: "Monorepo: one backlog with a scope field"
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
  - "work/"
  - "architecture/work/"
  - "infrastructure/work/"
  - "shared/work/"
---

# Monorepo: one backlog with a scope field

## Description

Merge the `work/` folder of every folder into one root `work/` with a `scope` field naming the folder, one `INDEX.md`, ids kept unique (the dated slug ids collide only where two folders used the same slug; rename the later one and fix its links).

Why it is not in the pull request that tidies the tree: Risky now: `work:check`, `work:index`, `work:claim`, the due scan (`due.yml` reads `work/` at the root), `requirements:trace` (work items satisfy requirements of their own folder's model), and the `touches` paths of about 150 records all read `work/` relative to a folder root; the tools take `--root`, so the change is a tool change plus a move, to be tested together. Do it in one pull request after the tools accept a `scope` and read the model of the scope's folder. The 59 records of `architecture/work`, 56 of `infrastructure/work`, 34 of `shared/work` and the few of the services, releases and www move; `touches` gain the folder prefix.

Acceptance: `mise run check` at the root is green after the change, and no reference to the old place is left.

## Log

- 2026-12-03, copilot / monorepo-whole (opus): opened by the cleanup pull request of the monorepo; the safe part of the list was done there, this part is left for the reason above.
