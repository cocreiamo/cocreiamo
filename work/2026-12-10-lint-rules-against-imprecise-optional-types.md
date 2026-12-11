---
id: "2026-12-10-lint-rules-against-imprecise-optional-types"
scope: .
title: "Evaluate the lint rules that catch an imprecise optional type, and turn on those that hold"
type: work-item
state: open
owner: enabling
author: "enabling / skill-intent"
priority: low
created: "2026-12-10"
satisfies: none
satisfies-reason: "the requirement is to be written with the check; it serves the skill modeling-data-types"
outcome: change
links: []
touches:
  - ".oxlintrc.json"
  - "shared/skills/modeling-data-types/SKILL.md"
value: 1
time-criticality: 1
risk-reduction: 2
size: 3
---

# Evaluate the lint rules that catch an imprecise optional type, and turn on those that hold

## Description

Rule 22 of `skills/writing-standards/SKILL.md`: what a program can refuse is a check first. `typescript/no-non-null-assertion` is already an error and `exactOptionalPropertyTypes` is on. Oxlint lists `no-unnecessary-condition` and `no-unnecessary-type-assertion`, the first in its nursery category and both needing type information. Whether a rule can find several optional fields in one type that should be a union is not known: `Unverified:` no Oxlint or TypeScript rule was found that does.

Acceptance: each candidate rule is tried on the tree and either turned on with its requirement, test and `_detects_violation` companion, or recorded as rejected with the number of false findings; the skill keeps the rules that remain a reader's judgement.

## Log

- 2026-12-10T00:00Z opened by enabling / skill-intent
