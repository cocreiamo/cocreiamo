---
id: "2026-12-03-a-pushed-branch-is-never-rewritten"
date: "2026-12-03"
decided: "A pushed branch is never rewritten and never deleted to hide a step: a mistake is fixed forward by a new commit, branches are brought up to date by merge, never by rebase, and nobody force-pushes."
words: "«si a tutto» (the evening list of 2026-12-03), approving the recording of the rule; the rule in the founder's own words: «si fa merge, mai rebase, mai force push»"
supersedes: none
alternatives:
  - "Allow rebase and force push on a branch that only one agent uses: rejected, several agents work on the same repository in parallel and a rewritten branch loses the visible proof of what each did, notably the claim branch of a work record."
  - "Forbid it by habit only: rejected, the rule is to become a ruleset on the branches of work, see the work item that protects them."
applied_in:
  - "skills/handling-denials/SKILL.md, rule 6"
  - "skills/running-a-lot/SKILL.md, rule 19"
  - "requirements/pushed-branch-is-never-rewritten.sysml"
recorded_by: copilot
---

The rule is the founder's standing rule of the parent folder (`CLAUDE.md`: «si fa merge, mai rebase, mai force push»), written without a deciding record in this repository; the founder approved recording it with «si a tutto» on 2026-12-03 (decision 62 b). The rule is violated today only in what no ruleset covers: the work and feature branches have no protection, and the work item `2026-12-03-protect-work-branches` closes that gap.
