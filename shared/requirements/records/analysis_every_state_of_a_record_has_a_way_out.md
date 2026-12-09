---
requirement: everyStateOfARecordHasAWayOut
method: analysis
date: "2026-12-06"
result: pass
holds: "Each of the states open, claimed, planning, running, inReview, rejected, stopped, deadEnd and blocked of RecordLife in factory-model.sysml has at least one outgoing transition; only merged and dropped have none."
---

# Analysis of the life of a record

Read the transitions of `RecordLife` in `shared/requirements/factory-model.sysml` one state at a time, after the founder's answers of 2026-12-06 added the planning step, the dead end and the blocked state.

- open: claim, stopByTheBrake, recordDropped.
- claimed: beginPlanning, claimReleased.
- planning: planned, planningFailed, planningDeadEnd.
- running: publish, runFailed, runCancelledByAChange, stopByTheKillSwitch, attemptDeadEnd, attemptLimitReached, replan.
- inReview: judgeBlocks, judgeSilentOnce (the judge started once more), judgeSilentTwice (to blocked), queueRemoves, personEditsTheBranch, queueMerges, stopByTheKillSwitchInReview.
- rejected: fixAfterRejection, attemptLimitAfterRejection.
- stopped: founderReopensStopped, founderDropsStopped.
- deadEnd: founderReopensDeadEnd, founderDropsDeadEnd.
- blocked: founderReopensBlocked, founderDropsBlocked.

merged and dropped are final. The analysis is repeated when a state or a transition changes.
