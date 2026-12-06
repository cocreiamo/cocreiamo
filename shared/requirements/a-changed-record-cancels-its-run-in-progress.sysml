package AChangedRecordCancelsItsRunInProgress {
    private import Shared::*;
    private import Traceability::*;

    requirement aChangedRecordCancelsItsRunInProgress {
        doc /* When a record changes on the default branch while its run is
             * active, the dispatcher shall cancel that run and, when the
             * record is still open, start a fresh run from the new version. */
        frame CollidingWork::collidingWork;
        frame UnstoppableAgent::unstoppableAgent;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day"; }
        @Characteristics { type = RequirementType::functional; rationale = "A run that continues on an old version of its record builds the wrong thing."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute recordIsPausedOrDropped : ScalarValues::Boolean;
        attribute runIsCancelledAndNoneStarts : ScalarValues::Boolean;
        require constraint edgeRecordIsPausedOrDropped { recordIsPausedOrDropped implies runIsCancelledAndNoneStarts }
        attribute onlyTheLogChanged : ScalarValues::Boolean;
        attribute runContinues : ScalarValues::Boolean;
        require constraint edgeOnlyTheLogChanged { onlyTheLogChanged implies runContinues }
        attribute scopeChanged : ScalarValues::Boolean;
        attribute runRestartsFresh : ScalarValues::Boolean;
        require constraint edgeScopeChanged { scopeChanged implies runRestartsFresh }
        attribute recordChangesTwiceInARow : ScalarValues::Boolean;
        attribute oneFreshRunStarts : ScalarValues::Boolean;
        require constraint edgeRecordChangesTwiceInARow { recordChangesTwiceInARow implies oneFreshRunStarts }
    }

    satisfy aChangedRecordCancelsItsRunInProgress by toolchain;

    verification def test_a_changed_record_cancels_its_run_in_progress {
        subject tools : Toolchain;
        objective { verify aChangedRecordCancelsItsRunInProgress; }
    }
}
