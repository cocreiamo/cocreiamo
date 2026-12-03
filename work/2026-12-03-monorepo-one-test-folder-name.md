---
id: "2026-12-03-monorepo-one-test-folder-name"
scope: architecture
title: "Monorepo: `tests/` in every folder"
type: work-item
state: open
owner: platform
author: copilot / monorepo-whole (opus)
priority: low
created: "2026-12-03"
satisfies: none
satisfies-reason: "The requirement is the one-monorepo target of the founder's decision; no requirement names this cleanup yet."
links:
  - "decisions/2026-12-03-the-target-is-one-public-monorepo-and-one-private-monorepo.md"
touches:
  - "services/"
  - "www/"
---

# Monorepo: `tests/` in every folder

## Description

One convention: `tests/` everywhere. Today `services/*/test` and `www/test` use `test/`; vitest configs, `tsconfig.json`, `package.json` scripts, `.taplo.toml` (`test/*.toml`), the naming register and the SysML verification mapping name `test/`.

Why it is not in the pull request that tidies the tree: Safe in principle, held for the pull request that introduces the npm workspace (`2026-12-03-monorepo-npm-and-uv-workspaces`), because both change the same configuration files and the three Workers share a vitest setup.

Acceptance: `mise run check` at the root is green after the change, and no reference to the old place is left.

## Log

- 2026-12-03, copilot / monorepo-whole (opus): opened by the cleanup pull request of the monorepo; the safe part of the list was done there, this part is left for the reason above.
