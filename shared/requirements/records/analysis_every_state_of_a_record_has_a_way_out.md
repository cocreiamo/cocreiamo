---
requirement: everyStateOfARecordHasAWayOut
method: analysis
date: "2026-12-06"
result: pass
holds: "Each of the states open, claimed, running, inReview, rejected and stopped of RecordLife in factory-model.sysml has at least one outgoing transition; only merged and dropped have none."
---

# Analysis of the life of a record

Read the transitions of `RecordLife` in `shared/requirements/factory-model.sysml` one state at a time, a second time after the first analysis found two missing exits.

- open: claim, stopByTheCap, recordDropped.
- claimed: begin, and claimReleased for a claim whose run ended before the author began (the first analysis found a claimed record with no exit but begin).
- running: publish, runFailed, runCancelledByAChange, stopByTheKillSwitch.
- inReview: judgeBlocks, judgeWithoutVerdict, queueRemoves, personEditsTheBranch, queueMerges, and stopByTheKillSwitchInReview (the first analysis found no exit when the kill switch is cleared while a lot waits for its judge).
- rejected: fixAfterRejection, stopByTheAttemptLimit.
- stopped: founderReopens, founderDrops.

merged and dropped are final. The analysis is repeated when a state or a transition changes.
