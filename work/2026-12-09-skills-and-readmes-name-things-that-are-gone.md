---
id: "2026-12-09-skills-and-readmes-name-things-that-are-gone"
scope: .
title: "Skills and agent files that contradict the code or point at nothing"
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
  - "shared/skills/verifying-hosted-first/SKILL.md"
  - "shared/references/templates/judge-review.md"
  - "shared/agents/platform.md"
value: 2
time-criticality: 2
risk-reduction: 2
size: 2
---

# Skills and agent files that contradict the code or point at nothing

## Description

Found by comparing the text of `shared/` with the tree.

1. `skills/verifying-hosted-first` rule 1: "none exists here, because this repository has no scheduled workflow"; 13 workflows are scheduled (handled in `2026-12-09-a-failed-scheduled-run-opens-no-work-record`).
2. `skills/using-github-actions` rule 14 says a red scheduled run notifies nobody and nothing opens an item, true today for twelve of the thirteen; it must say which.
3. `agents/platform.md` points at `skills/infrastructure-adopting-existing-resources/SKILL.md`, which does not exist; `references/templates/judge-review.md` points at `skills/example/SKILL.md` (an example, but it is read as a link).
4. `skills/verifying-hosted-first` rule 1 and the table say a push to a draft runs the commit moment hosted, and that the full suite runs at promotion: read `ci.yml` and `promote.yml` once against each sentence and note each divergence.

Severity: minor.

Acceptance: a test resolves every `skills/<name>/SKILL.md` pointer of `shared/` and `architecture/` (outside decisions, learnings and postmortems) against the tree, with its `_detects_violation` companion; each divergence of point 4 is either corrected in the skill or opens a record.

Verified by: the new test red on a pointer to a missing skill.

## Log

- 2026-12-09T00:00Z opened by platform / audit-shared-ci (opus); severity minor
