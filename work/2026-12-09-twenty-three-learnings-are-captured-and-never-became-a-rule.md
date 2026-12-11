---
id: "2026-12-09-twenty-three-learnings-are-captured-and-never-became-a-rule"
scope: .
title: "23 learnings have the status captured: no rule, form or check yet"
type: work-item
state: open
owner: platform
author: "platform / audit-shared-ci (opus)"
priority: normal
created: "2026-12-09"
satisfies: none
satisfies-reason: "found by the audit of shared, the workflows and architecture; the requirement it serves is named in the description"
outcome: change
links: ["work/2026-12-03-learning-distillation-plan.md"]
touches:
  - "architecture/learnings/"
  - "shared/skills/learning-cycle/SKILL.md"
value: 2
time-criticality: 1
risk-reduction: 2
size: 5
---

# 23 learnings have the status captured: no rule, form or check yet

## Description

Found by reading the `status` of the 132 learnings: 23 are `captured` (neither promoted nor rejected); 18 are rejected as superseded; the rest are promoted. The core says "record each learning and decision as a rule, form or check". The record `2026-12-03-learning-distillation-plan` and `2026-12-03-effectiveness-review-in-learnings-owner-and-treatment` exist; nothing ages a captured learning.

Severity: minor.

Acceptance: the 23 are each given one of promoted, rejected with the reason, or a record in `work/` naming the rule to write (a swarm batch of five per record); a check fails a learning `captured` for more than 30 days, with its `_detects_violation` companion.

Verified by: `mise run records:check` red on a learning dated 40 days ago still captured.

## Log

- 2026-12-09T00:00Z opened by platform / audit-shared-ci (opus); severity minor
