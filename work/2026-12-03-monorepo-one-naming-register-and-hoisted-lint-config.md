---
id: "2026-12-03-monorepo-one-naming-register-and-hoisted-lint-config"
scope: architecture
title: "Monorepo: one naming register"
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
  - "naming.toml"
  - ".prettierrc.json"
  - ".taplo.toml"
  - "_typos.toml"
  - ".prettierignore"
value: 2
time-criticality: 2
risk-reduction: 1
size: 3
---

# Monorepo: one naming register and one copy of the lint configuration

## Description

One `naming.toml`, one `.prettierrc.json`, `.taplo.toml`, `_typos.toml`, `.prettierignore` and `.node-version` at the root, folder-specific exceptions only as sections or overrides.

Why it is not in the pull request that tidies the tree: Not done now, each for a reason. `naming.toml`: each folder has its own `legacy_max` ratchets and classes; the check discovers by globs per root, so one register needs a `scope` per class and a changed tool. `.prettierrc.json`: the services use `printWidth` 140 and 4-space indent, the other folders use the defaults; a root file would reformat about a thousand files. `.taplo.toml`, `_typos.toml`, `.prettierignore`: they differ by folder (`test/*.toml`, `*.enc.yaml`, the founder's words) and prettier reads `.prettierignore` only from the working directory; hoisting them needs the lint to run once at the root over the whole tree, with the folder `lint` tasks reduced to ruff, tsc and npm. `.node-version`: `www/.node-version` says 22 while its `mise.toml` pins 26.13.1, the services say 26.13.1; aligned with the Node versions of the previous item. Hoisted already: `.editorconfig`, `.gitattributes`, `.gitignore`, `committed.toml`, `.devcontainer`, `.git-blame-ignore-revs`, `LICENSE`, `LICENSES/`, `REUSE.toml` (releases and www keep one of their own), SECURITY, CONTRIBUTING and CODE_OF_CONDUCT. `adrs.toml` stays per folder: `adr_dir` is relative to the file.

Acceptance: `mise run check` at the root is green after the change, and no reference to the old place is left.

## Progress (2026-12-04)

Done: one `.prettierrc.json`, `.prettierignore`, `.taplo.toml`, `_typos.toml` and `.node-version` at the root. Left: one `naming.toml`, which needs a `scope` per class in the naming tool.

## Log

- 2026-12-03, copilot / monorepo-whole (opus): opened by the cleanup pull request of the monorepo; the safe part of the list was done there, this part is left for the reason above.
