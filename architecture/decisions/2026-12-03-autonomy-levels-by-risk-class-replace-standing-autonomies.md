---
id: "2026-12-03-autonomy-levels-by-risk-class-replace-standing-autonomies"
date: "2026-12-03"
decided: "Autonomy levels by risk class and auto-merge replace the standing autonomies of the coordinator: the standing 'act on recommendations and report' (line 1 of the decision request), the product session's authority to decide and merge (line 3) and the merge authorisation for shared standards (line 8) end."
words: "si a tutti consigli"
supersedes: 2026-11-29-act-on-recommendations-without-asking
applied_in:
  - "work/2026-12-03-decision-request-ten-records-under-review.md"
  - "strategy/operating-model.md"
recorded_by: copilot
---

The words were said in Italian on 2026-12-03, as the answer to `work/2026-12-03-decision-request-ten-records-under-review.md` (bulk answer: yes to every recommendation; this record covers lines 1, 3 and 8).

The field `supersedes` holds one record; this decision also supersedes `2026-11-28-session-autonomy-product-session` and `2026-11-28-merge-authorisation-shared-standards`, named here.

## Context

Three records gave the coordinator a standing authorisation: act on its own recommendations and report, decide reversible choices and merge ordinary pull requests in the product session, merge standards pull requests at the founder's request. Their scope and class were the coordinator's reading. Since then the founder decided to lead as senior architect (`2026-12-03-the-founder-leads-as-senior-architect`) and auto-merge was turned on (`2026-12-03-auto-merge-is-on`).

## Decision

- No agent holds a standing authorisation to act and report. Autonomy is by risk class, promoted on measured results (`strategy/operating-model.md`): documentation alone; code with tests alone, with the judge; platform with the judge and the founder's apply approval; one-way doors, agent configuration and releases always the founder.
- Auto-merge is the merge mechanism; the guard is the required checks, the judge and CODEOWNERS (the founder owns governance and agent configuration), not an authorisation by interpretation.
- The exclusions of the old records (release pull request, denials never worked around, an instruction from another session) stay in the skills `one-way-doors` and `handling-denials`.

## Consequences

- An agent that proposes something the levels do not let it do alone waits for the founder.
- The three old records are history; their reasoning stays readable.

## Undo

Re-grant a standing authorisation by a new decision with `scope`, `class` and `end`.
