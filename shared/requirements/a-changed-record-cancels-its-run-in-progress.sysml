package AChangedRecordCancelsItsRunInProgress {
    private import Shared::*;
    private import Traceability::*;

    requirement aChangedRecordCancelsItsRunInProgress {
        doc /* When the state, the touches or the description of a record
             * changes on the default branch while its run is active, the
             * dispatcher shall cancel that run and, when the record is still
             * open, start one fresh run from the latest version. */
        frame CollidingWork::collidingWork;
        frame UnstoppableAgent::unstoppableAgent;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day"; }
        @Characteristics { type = RequirementType::functional; rationale = "A run that continues on an old version of its record builds the wrong thing."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy aChangedRecordCancelsItsRunInProgress by toolchain;

    verification def test_a_changed_record_cancels_its_run_in_progress {
        subject tools : Toolchain;
        objective { verify aChangedRecordCancelsItsRunInProgress; }
    }
}
