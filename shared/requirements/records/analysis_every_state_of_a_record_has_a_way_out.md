---
requirement: everyStateOfARecordHasAWayOut
method: analysis
date: "2026-12-06"
result: pass
holds: "Each of the states open, claimed, running, inReview, rejected and stopped of RecordLife in shared.sysml has at least one outgoing transition; only merged and dropped have none."
---

# Analysis of the life of a record

Read the transitions of `RecordLife` in `shared/requirements/shared.sysml` one state at a time: open (claim, stopByTheCap, recordDropped), claimed (begin), running (publish, runFailed, runCancelledByAChange, stopByTheKillSwitch), inReview (judgeBlocks, judgeWithoutVerdict, queueRemoves, personEditsTheBranch, queueMerges), rejected (fixAfterRejection, stopByTheAttemptLimit), stopped (founderReopens, founderDrops). The analysis is repeated when a state or a transition changes.
