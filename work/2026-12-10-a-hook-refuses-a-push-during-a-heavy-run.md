---
id: "2026-12-10-a-hook-refuses-a-push-during-a-heavy-run"
scope: .
title: "A hook refuses a push or a return to draft while the heavy run of that pull request is in progress"
type: work-item
state: dropped
closed: "2026-12-12"
owner: enabling
author: "enabling / skill-intent"
priority: normal
created: "2026-12-10"
satisfies: [aPushIsRefusedWhileAHeavyRunOfTheBranchIsInProgress]
outcome: change
links: []
touches:
  - "shared/skills/protecting-heavy-runs/SKILL.md"
value: 3
time-criticality: 2
risk-reduction: 5
size: 3
---

# A hook refuses a push or a return to draft while the heavy run of that pull request is in progress

## Description

Rule 1 of `skills/protecting-heavy-runs/SKILL.md` says no push and no return to draft while a heavy run of the pull request is in progress, because either cancels the run. It rests on an agent reading the skill. A hook of the assistant (a source that belongs to no tool, `principles/keeping-tools-replaceable.md`) can read the state of the pull request and refuse the push or the draft toggle, naming the run to wait for.

Found by the audit of the skills of 2026-12-10 (rule 22 of `skills/writing-standards/SKILL.md`): the rule is enforceable, so it is a check first and prose second. Until the check exists the skill keeps the know-how and says so.

Acceptance: the hook, its requirement, its test and its `_detects_violation` companion exist; rule 1 of the skill is deleted from prose and the skill keeps rules 2 and 3.

## Log

- 2026-12-10T00:00Z opened by enabling / skill-intent
- 2026-12-10T12:30Z done by enabling / checks: The hook refuse-push-during-heavy-run (shared/tools/src/lib/hook-heavy-run.ts) refuses a push or a return to draft while a ci.yml run of the branch is in progress; requirement aPushIsRefusedWhileAHeavyRunOfTheBranchIsInProgress, its test and its companion exist; rule 1 of the skill is deleted from prose.
- 2026-12-12T00:00Z backlog cut 1 by platform / lane backlog-cut-1 (sonnet) from cocreiamo: closed (dropped, superseded), founder's decision of 2026-12-12 («tutto resto si ok tutto come consigli»). superseded by the agent port of PR #178 (founder 2026-12-12)
