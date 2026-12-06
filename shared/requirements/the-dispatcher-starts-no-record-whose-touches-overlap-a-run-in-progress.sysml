package TheDispatcherStartsNoRecordWhoseTouchesOverlapARunInProgress {
    private import Shared::*;
    private import Traceability::*;

    requirement theDispatcherStartsNoRecordWhoseTouchesOverlapARunInProgress {
        doc /* The dispatcher shall not start a run for a record whose touches
             * overlap the touches of a run in progress. */
        frame CollidingWork::collidingWork;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day"; }
        @Characteristics { type = RequirementType::functional; rationale = "Two runs that change one file produce a conflict at the merge, however good each is."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute onePatternContainsTheOther : ScalarValues::Boolean;
        attribute recordWaits : ScalarValues::Boolean;
        require constraint edgeOnePatternContainsTheOther { onePatternContainsTheOther implies recordWaits }
        attribute overlappingRunEnds : ScalarValues::Boolean;
        attribute waitingRecordStartsOnTheNextEvent : ScalarValues::Boolean;
        require constraint edgeOverlappingRunEnds { overlappingRunEnds implies waitingRecordStartsOnTheNextEvent }
        attribute bothRecordsStartAtTheSameInstant : ScalarValues::Boolean;
        attribute oneStartsAndTheOtherWaits : ScalarValues::Boolean;
        require constraint edgeBothRecordsStartAtTheSameInstant { bothRecordsStartAtTheSameInstant implies oneStartsAndTheOtherWaits }
    }

    satisfy theDispatcherStartsNoRecordWhoseTouchesOverlapARunInProgress by toolchain;

    verification def test_the_dispatcher_starts_no_record_whose_touches_overlap_a_run_in_progress {
        subject tools : Toolchain;
        objective { verify theDispatcherStartsNoRecordWhoseTouchesOverlapARunInProgress; }
    }
}
