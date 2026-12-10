---
id: "2026-12-10-scattered-optionals-signal-an-imprecise-data-model"
date: "2026-12-10"
observed_by: copilot
observed: "The founder noted that scattered `?`, `| null` and `| undefined` usually signal an imprecise data model, with four antipatterns (several states in one type, the same check repeated, one type for two purposes, a lookup that silently returns undefined) and their cures."
evidence:
  - "The founder's note to the session of 2026-12-10, passed on by the coordinator while the skills were audited."
proposed_home: "skill: modeling-data-types"
status: "promoted to skills/modeling-data-types/SKILL.md at #146"
---

# Scattered optionals signal an imprecise data model

Promoted in the same change as a task skill; what a lint rule can refuse is the work record `2026-12-10-lint-rules-against-imprecise-optional-types`.
