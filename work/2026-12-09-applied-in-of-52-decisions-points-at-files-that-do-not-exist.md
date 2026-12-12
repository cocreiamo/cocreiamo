---
id: "2026-12-09-applied-in-of-52-decisions-points-at-files-that-do-not-exist"
scope: .
title: "applied_in of 52 decisions names 60 paths that resolve nowhere"
type: work-item
state: open
owner: platform
author: "platform / audit-shared-ci (opus)"
priority: low
created: "2026-12-09"
satisfies: none
satisfies-reason: "found by the audit of shared, the workflows and architecture; the requirement it serves is named in the description"
outcome: change
links: []
touches:
  - "architecture/decisions/"
  - "shared/tests/test_records.py"
value: 2
time-criticality: 1
risk-reduction: 2
size: 3
---

# applied_in of 52 decisions names 60 paths that resolve nowhere

## Description

Found by resolving every `applied_in` entry of the 201 decisions against the root, `shared/`, `architecture/`, `anima/`, `infrastructure/` and `services/`: 52 decisions have 60 entries that resolve to nothing (for example `agents/enabling.md`, `roles/implementer.md`, `roles/coordinator.md`, `skills/governing-parallel-work/SKILL.md`, `skills/triaging-issues/SKILL.md`, `products/founders-desk.md`, `cocreiamo/.github`, `issue 42, closed`, and "this record"). Several are free text. A record is history and is not rewritten (rule of `architecture/AGENTS.md`), so the fix is the form: the paths are written from the root of the monorepo and a path that was later removed is noted by a `superseded_by` line, not rewritten.

Severity: minor.

Acceptance: a check lists, for each decision, an `applied_in` entry that does not resolve from the root and is not covered by a recorded removal (a table `architecture/decisions/removed-paths.toml` mapping the old path to the commit or decision that removed it); new decisions must pass it; the 60 entries are mapped once.

Verified by: the check red on a decision citing a misspelt path.

## Log

- 2026-12-09T00:00Z opened by platform / audit-shared-ci (opus); severity minor
- 2026-12-12T00:00Z platform / backlog-cut-2 (sonnet) from cocreiamo: done with the knowledge reorganization (PR #199); the record stays open for what that reorganization left, by the founder's decision of 2026-12-12.
