---
id: "2026-12-03-monorepo-npm-and-uv-workspaces"
scope: architecture
title: "Monorepo: npm workspaces and one uv workspace"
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
  - "services/"
  - "www/"
  - "shared/pyproject.toml"
  - "infrastructure/pyproject.toml"
---

# Monorepo: npm workspaces and one uv workspace

## Description

One root `package.json` and one `package-lock.json` for `services/*` and `www`; one uv workspace (`shared` and `infrastructure`) with one `uv.lock`.

Why it is not in the pull request that tidies the tree: Risky now: the three Workers pin different `wrangler`, `vitest` and `@cloudflare/*` ranges, `www` pins Eleventy and Tailwind, and the lock files are generated (never edited by hand): a workspace re-resolves all of them at once and a Worker could change its runtime in a pull request that claims to move files. The Python projects need `python = 3.13.*` (shared) and 3.15 (infrastructure) which one workspace cannot satisfy: align the Python first. Do the npm workspace with the lock regenerated and `npm test` of each Worker green, in its own pull request.

Acceptance: `mise run check` at the root is green after the change, and no reference to the old place is left.

## Log

- 2026-12-03, copilot / monorepo-whole (opus): opened by the cleanup pull request of the monorepo; the safe part of the list was done there, this part is left for the reason above.
