package EveryStateOfARecordHasAWayOut {
    private import Shared::*;
    private import Traceability::*;

    requirement everyStateOfARecordHasAWayOut {
        doc /* Every state of the life of a record, except merged and dropped,
             * shall have at least one transition to another state. */
        frame CollidingWork::collidingWork;
        frame UnstoppableAgent::unstoppableAgent;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day"; }
        @Characteristics { type = RequirementType::quality; rationale = "A state without an exit leaves a record that nobody can move and a budget that nobody can recover."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy everyStateOfARecordHasAWayOut by toolchain;

    verification def analysis_every_state_of_a_record_has_a_way_out {
        subject tools : Toolchain;
        @VerifiedBy { method = VerificationMethod::'analysis'; }
        objective { verify everyStateOfARecordHasAWayOut; }
    }
}
