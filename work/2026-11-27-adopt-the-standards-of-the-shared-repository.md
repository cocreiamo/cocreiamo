---
id: "2026-11-27-adopt-the-standards-of-the-shared-repository"
scope: infrastructure
title: "Adopt the standards of the shared repository"
type: change-request
state: dropped
owner: platform
author: coordinator-export (sonnet) from infrastructure
created: "2026-11-27"
closed: null
origin: GitHub issue cocreiamo/infrastructure#14
labels: []
---

# Adopt the standards of the shared repository

## Issue body (2026-11-27, founder)

What this repository does not yet meet of the shared standards (cocreiamo/.github, here as `shared/`), as of 2026-11-29. Each line is a task; a line leaves when a change that meets it is merged. The shared standard says a standard only declares: this list is where adoption is kept.

## Done

- [x] A register of the founder's decisions, standing authorisations with scope, kinds of action and end (#63).
- [x] The three labels the founder's page reads: `awaits-founder`, `founder-only`, `drift`; a drift issue carries its label (#64).
- [x] Who approves an apply and how much of the plan is read first (`docs/runbooks/pipeline.md`, #62).
- [x] Checks at commit are the fast ones; the full set runs hosted; the local hooks keep formatting and the secret scan (#52, #61, #67).
- [x] The agent of this repository is the shared charter and core; `AGENTS.md` points to them (#64).
- [x] A register of learnings (#64).
- [x] `shared/` pinned to a commit; the shared checks of names and of comments are part of every check (#68).
- [x] A changed model is validated again, a failed one is never recorded as passed (#67).
- [x] The tasks of the pipeline are run by a test on a throwaway tree (#67).
- [x] A required check cannot be skipped (#67).
- [x] Each requirement names the moment it is verified at (#69).
- [x] Budgets of time per moment and of hosted jobs, thresholds of the model held by the limits of the jobs (#72).
- [x] The class of cloud resource names, declared and checked (#72).
- [x] The code of conduct and the common contributing rules come from the shared repository (#73).
- [x] Comments of configuration and shell read by hand: dates, history and narration removed (#74).
- [x] Every check has a companion that shows it failing, and a check keeps it so (#75).

## To do

1. [ ] The reusable workflows of the shared repository replace this repository's copies. Waits on the shared repository: its workflows run on an older runner image and cannot key a cache on the files of the model, so calling them today would undo two things this repository has. Asked of it on 2026-11-29. Changing the names of the required checks then takes three changes in order (both names reported, the rule changed, the old jobs removed).

Not planned: running several lots in parallel; this repository works one change at a time.

- 2026-12-04T12:00Z dropped by copilot / parent-session (opus): Only open line is "call the shared workflows"; shared and infrastructure are one tree
- 2026-12-04T06:30Z dropped by copilot / parent-session (opus) in the backlog triage: shared and infrastructure are one tree; every folder runs the one check.yml
