---
id: "2026-12-03-decision-request-ten-records-under-review"
scope: architecture
title: "Decision request: ten records in conflict with the decision that the founder leads as senior architect"
type: decision-request
state: done
owner: founder
author: coordinator
priority: high
created: "2026-12-03"
links:
  - "decisions/2026-12-03-the-founder-leads-as-senior-architect.md"
  - "strategy/operating-model.md"
  - "decisions/2026-12-03-autonomy-levels-by-risk-class-replace-standing-autonomies.md"
  - "decisions/2026-12-03-skills-have-no-size-budget-the-system-prompt-has-an-alert.md"
  - "decisions/2026-12-03-verification-that-matters-is-folded-into-hosted-first.md"
  - "decisions/2026-12-03-defects-and-tidying-of-documentation-are-fixed-without-asking.md"
  - "decisions/2026-12-03-three-records-confirmed-by-the-founder.md"
---

# Decision request: ten records in conflict with the decision that the founder leads as senior architect

## Description

[`decisions/2026-12-03-the-founder-leads-as-senior-architect.md`](../decisions/2026-12-03-the-founder-leads-as-senior-architect.md) lists ten records it conflicts with and leaves the ruling to the founder. This request reads each and recommends. The old records are not edited; a yes on a line means a new record that supersedes or narrows it, written in the next wave. Answer per line: `yes` (take the recommendation) or `no` (say what instead). `yes` to all is the bulk answer.

Reference for the autonomy lines: the operating model gives autonomy by risk class, promoted on measured results (documentation alone; code with tests alone with the judge; platform with the founder's apply approval; one-way doors, agent configuration and releases always the founder). Auto-merge is on (decision 2026-12-03-auto-merge-is-on).

| #   | Record                                                                                                                                         | What it says                                                                                                                                                 | Conflict                                                                                                                   | Recommendation                                                                                                                                                                                                           | Undo                                                  |
| --- | ---------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------ | -------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ----------------------------------------------------- |
| 1   | [`2026-11-29-act-on-recommendations-without-asking`](../decisions/2026-11-29-act-on-recommendations-without-asking.md)                         | The coordinator acts on its own recommendations and reports, not asks.                                                                                       | A standing "act and report" where the founder now decides design and one-way doors.                                        | Supersede: the autonomy levels by risk class replace it; its exclusions (release pull request, denials never worked around, instruction from another session) already live in skills one-way-doors and handling-denials. | Revive by a new decision.                             |
| 2   | [`2026-11-27-defects-are-fixed-without-asking`](../decisions/2026-11-27-defects-are-fixed-without-asking.md)                                   | Defects, stale text, duplication and disorder are fixed without asking; rulings taken alone, reported after.                                                 | "Rulings taken alone" outruns autonomy reached by maturity.                                                                | Keep with a narrower scope: defects and tidying of documentation fixed without asking (the documentation class); a ruling that changes design goes to the founder.                                                       | Widen again on measured results.                      |
| 3   | [`2026-11-28-session-autonomy-product-session`](../decisions/2026-11-28-session-autonomy-product-session.md)                                   | The product session decides reversible choices and merges ordinary pull requests with green checks, until revoked.                                           | A standing authorisation, with scope and class that are the coordinator's reading, which this decision does not grant yet. | Supersede: auto-merge and the autonomy levels are the new mechanism; the "until revoked" authorisation is revoked.                                                                                                       | Re-grant by a new decision with scope, class and end. |
| 4   | [`2026-11-28-naming-choices-of-the-coordinator`](../decisions/2026-11-28-naming-choices-of-the-coordinator.md)                                 | Five naming-standard choices (requirement name, postmortem file form, branch form, title length, check names), each with its undo, taken by the coordinator. | Design choices taken under a standing autonomy.                                                                            | Keep: they are reversible and in force and the naming check enforces them; the founder confirms them as architect with this yes.                                                                                         | Each choice has its stated undo.                      |
| 5   | [`2026-11-28-budgets-raised-under-autonomy`](../decisions/2026-11-28-budgets-raised-under-autonomy.md)                                         | Size budgets of profile, role and charter raised; a principal-profile budget set.                                                                            | Budgets raised by the coordinator under a standing autonomy.                                                               | Supersede, by the byte-budget policy that wave 1-B writes after your remark that the thresholds may not make sense.                                                                                                      | The new record names the old numbers.                 |
| 6   | [`2026-11-28-charter-budget-raised`](../decisions/2026-11-28-charter-budget-raised.md)                                                         | Charter budget raised from 3200 to 3800 bytes.                                                                                                               | Same as line 5, and it overlaps it (line 5 later set 4100).                                                                | Supersede together with line 5.                                                                                                                                                                                          | As line 5.                                            |
| 7   | [`2026-11-29-a-lot-enters-its-integration-branch-as-one-commit`](../decisions/2026-11-29-a-lot-enters-its-integration-branch-as-one-commit.md) | Each lot is squash-merged into its wave branch; the default branch enters the wave branch by a merge commit, never squashed.                                 | Taken by the coordinator without the founder's yes.                                                                        | Keep: it is reversible, matches the merge queue and the rule merge, never rebase; confirm it as architect.                                                                                                               | Supersede it; squashed commits stay.                  |
| 8   | [`2026-11-28-merge-authorisation-shared-standards`](../decisions/2026-11-28-merge-authorisation-shared-standards.md)                           | The coordinator may merge standards pull requests written at the founder's request, checks green, until revoked.                                             | A standing merge authorisation, where governance becomes autonomous only through maturity.                                 | Supersede: auto-merge is on, and agent configuration and standards in `.github` are guarded by the founder as code owner (self-modification gate).                                                                       | Re-grant by a new decision.                           |
| 9   | [`2026-11-29-verification-that-matters-runs-hosted`](../decisions/2026-11-29-verification-that-matters-runs-hosted.md)                         | The workstation runs only what protects the push; the verification that matters runs hosted. A reading of the coordinator that extends line 10.              | An extension by the coordinator, to be confirmed.                                                                          | Supersede, folded into line 10: the operating model (autonomy in Actions, copilot local) states the same, so one record remains.                                                                                         | Revive by a new decision.                             |
| 10  | [`2026-11-28-hosted-first-verification`](../decisions/2026-11-28-hosted-first-verification.md)                                                 | Verification is hosted first: only secret scan, signature and format before a push; early push with a draft pull request; blocking watch.                    | The design as decided under the earlier way of working.                                                                    | Keep: it matches the operating model; confirm as architect.                                                                                                                                                              | Supersede it.                                         |

Summary of the recommendation: supersede 1, 3, 5, 6, 8, 9; keep 4, 7, 10; keep narrower 2.

## Answer

Founder, 2026-12-03 (said in Italian): «si a tutti consigli». Yes to every recommendation: supersede 1, 3, 5, 6, 8, 9; keep 4, 7, 10; keep 2 narrowed to documentation and tidying.

## Result

- Lines 1, 3, 8: [`2026-12-03-autonomy-levels-by-risk-class-replace-standing-autonomies`](../decisions/2026-12-03-autonomy-levels-by-risk-class-replace-standing-autonomies.md).
- Lines 5, 6: [`2026-12-03-skills-have-no-size-budget-the-system-prompt-has-an-alert`](../decisions/2026-12-03-skills-have-no-size-budget-the-system-prompt-has-an-alert.md), by the founder's budget policy of the same afternoon.
- Line 9, folded into 10: [`2026-12-03-verification-that-matters-is-folded-into-hosted-first`](../decisions/2026-12-03-verification-that-matters-is-folded-into-hosted-first.md).
- Line 2, narrowed: [`2026-12-03-defects-and-tidying-of-documentation-are-fixed-without-asking`](../decisions/2026-12-03-defects-and-tidying-of-documentation-are-fixed-without-asking.md).
- Lines 4, 7, 10 confirmed: [`2026-12-03-three-records-confirmed-by-the-founder`](../decisions/2026-12-03-three-records-confirmed-by-the-founder.md).

The old records are not edited (a record is history); the new ones name them. `supersedes` holds one record, so the others are named in the body of the new record.

## Log

- 2026-12-03, coordinator-copilot (sonnet) from architecture: answer recorded, records written, state set to done.
