---
id: "2026-12-03-monorepo-one-set-of-tool-versions"
scope: architecture
title: "Monorepo: one set of tool versions and one mise.lock"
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
  - "mise.toml"
  - "mise.lock"
---

# Monorepo: one set of tool versions and one mise.lock

## Description

The root `mise.toml` pins one version of each shared tool; a folder adds only what it alone needs.

Why it is not in the pull request that tidies the tree: mise in monorepo mode keeps one `mise.lock` next to each config file that has tools: there is no single lock for the folders. The root holds the shared tools and its lock; a folder's config would still name a tool it adds and carry a lock of its own. Today the folders pin the same tool at the same version except Python (3.13.18 in shared and architecture; 3.15.2 in infrastructure, releases, the services and www) and Node (24.22.3 in shared and architecture; 26.13.1 in infrastructure, the services and www; `www/.node-version` says 22). Align Python and Node first (one pull request), then remove the duplicated tool lines from the folders and regenerate each lock with `mise lock`. Not done now: a version change must not travel with a restructuring.

Acceptance: `mise run check` at the root is green after the change, and no reference to the old place is left.

## Log

- 2026-12-03, copilot / monorepo-whole (opus): opened by the cleanup pull request of the monorepo; the safe part of the list was done there, this part is left for the reason above.
