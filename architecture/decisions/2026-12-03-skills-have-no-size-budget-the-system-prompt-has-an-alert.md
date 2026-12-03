---
id: "2026-12-03-skills-have-no-size-budget-the-system-prompt-has-an-alert"
date: "2026-12-03"
decided: "Skills have no size budget; the always-loaded context (agents/core.md, AGENTS.md and anything loaded every session) has only an alert, a warning that something is wrong, never a failure; charters and roles have no budget. This replaces the raised budgets of profile, role and charter."
words: "meglio skill grandi che non hanno budget token, token system prompt solo un alert o comunque un segnale che c'è qualcosa che non va"
supersedes: 2026-11-28-budgets-raised-under-autonomy
applied_in:
  - "work/2026-12-03-decision-request-ten-records-under-review.md"
  - "cocreiamo/.github: requirements/shared.sysml requirement R21 (work of wave 1-B)"
recorded_by: copilot
---

The words were said in Italian on 2026-12-03. This also answers lines 5 and 6 of the decision request (yes to supersede).

The field `supersedes` holds one record; this decision also supersedes `2026-11-28-charter-budget-raised`, named here.

## Context

The size budgets of the environment profile, the role file and the charter were raised several times under the coordinator's standing autonomy: charter 3200 to 3800 (`2026-11-28-charter-budget-raised`), then 1800 bytes for the profile, 1400 for the role, 4100 for the charter and 2000 for the principal profile (`2026-11-28-budgets-raised-under-autonomy`). The founder doubted that byte thresholds make sense.

## Decision

- Skills: no size budget at all. A large skill is better than a split that loses its rules.
- Always-loaded context (the system prompt: `agents/core.md`, `AGENTS.md` and anything loaded in every session): a size alert only, a signal that something is wrong. It never fails a check.
- Charters and roles: no budget.

## Consequences

- The budget check of R21 becomes an alert on the always-loaded context only; the old numbers (1800, 1400, 4100, 2000, and the earlier 3200 and 3800) stop being limits.
- No agent raises a budget any more; there is none to raise.

## Undo

Set a budget again by a new decision that names the number and the class it applies to.
