---
id: "2026-12-10-a-check-fails-a-licence-that-is-not-the-default"
scope: .
title: "A check fails a repository whose licence differs from the default and does not declare the departure"
type: work-item
state: done
closed: "2026-12-10"
owner: enabling
author: "enabling / skill-intent"
priority: low
created: "2026-12-10"
satisfies: [aRepositoryLicenceThatIsNotTheDefaultDeclaresItsDeparture]
outcome: change
links: []
touches:
  - "shared/skills/licensing-repositories/SKILL.md"
value: 2
time-criticality: 1
risk-reduction: 3
size: 2
---

# A check fails a repository whose licence differs from the default and does not declare the departure

## Description

Rule 1 of `skills/licensing-repositories/SKILL.md` fixes AGPL-3.0-or-later as the default licence unless the repository states otherwise in its own licence files. `mise run licenses:check` (R7) checks that every file is licensed, not that the licence is the default or that a departure is declared. A check reading `REUSE.toml` and `LICENSES/` closes it.

Found by the audit of the skills of 2026-12-10 (rule 22 of `skills/writing-standards/SKILL.md`): the rule is enforceable, so it is a check first and prose second. Until the check exists the skill keeps the know-how and says so.

Acceptance: the check, its requirement and its companion exist; rule 1 of the skill is deleted from prose and rule 2 (the founder confirms the summary in chat) stays as the procedure.

## Log

- 2026-12-10T00:00Z opened by enabling / skill-intent
- 2026-12-10T12:30Z done by enabling / checks: The check licenses:check-default (shared/tools/src/lib/licence-default.ts) fails a REUSE.toml that states a licence other than AGPL-3.0-or-later without a Departs from line; requirement aRepositoryLicenceThatIsNotTheDefaultDeclaresItsDeparture, its test and its companion exist; rule 1 of the skill is deleted from prose and rule 2 stays.
