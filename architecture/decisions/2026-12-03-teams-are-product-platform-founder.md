---
id: "2026-12-03-teams-are-product-platform-founder"
date: "2026-12-03"
decided: "Three teams: product, platform, founder. Enabling becomes an activity of the platform; .github and infrastructure belong to the platform; architecture belongs to the founder, who manages it with the copilot."
words: "ma architecture lo devo poter gestire con copilota"
supersedes: 2026-11-28-enabling-team
applied_in:
  - "strategy/operating-model.md"
recorded_by: copilot
---

The words were said in Italian on 2026-12-03. The rest is relayed by the coordinator, not verbatim, from point 2 of the founder's answer.

## Context

`2026-11-28-enabling-team` created a third team that owns the shared repository and improves how the others work; `2026-12-03-a-team-is-an-agent` kept it in the model. In practice enabling and platform share the same repositories and the same changes.

## Decision

- Teams: product, platform, founder.
- Enabling is an activity of the platform, not a team: improving how the others work is platform work.
- `.github` (the shared repository) and infrastructure belong to the platform.
- architecture belongs to the founder, who must be able to manage it with the copilot; it is not given to an autonomous team.

## Consequences

- Work items with `owner: enabling` become `owner: platform`.
- `2026-11-28-platform-and-product-teams` stays in force for the two teams it names.

## Undo

Create a team by a new decision that names its repositories.
