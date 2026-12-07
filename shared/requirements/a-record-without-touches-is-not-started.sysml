package ARecordWithoutTouchesIsNotStarted {
    private import Shared::*;
    private import Traceability::*;

    requirement aRecordWithoutTouchesIsNotStarted {
        doc /* The dispatcher shall not start a record that declares no
             * touches. */
        frame CollidingWork::collidingWork;
        frame SelfModification::selfModification;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A missing scope must never be read as every scope."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy aRecordWithoutTouchesIsNotStarted by toolchain;

    verification def test_a_record_without_touches_is_not_started {
        subject tools : Toolchain;
        objective { verify aRecordWithoutTouchesIsNotStarted; }
    }
}
