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
        @Characteristics { type = RequirementType::quality; rationale = "A state without an exit leaves a record that nobody can move and a budget that nobody can recover."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute recordIsRejected : ScalarValues::Boolean;
        attribute transitionToOpenOrStopped : ScalarValues::Boolean;
        require constraint edgeRecordIsRejected { recordIsRejected implies transitionToOpenOrStopped }
        attribute recordIsStopped : ScalarValues::Boolean;
        attribute transitionToOpenByTheFounder : ScalarValues::Boolean;
        require constraint edgeRecordIsStopped { recordIsStopped implies transitionToOpenByTheFounder }
        attribute recordIsInReviewWithoutAVerdict : ScalarValues::Boolean;
        require constraint edgeRecordIsInReviewWithoutAVerdict { recordIsInReviewWithoutAVerdict implies transitionToOpenOrStopped }
    }

    satisfy everyStateOfARecordHasAWayOut by toolchain;

    verification def analysis_every_state_of_a_record_has_a_way_out {
        subject tools : Toolchain;
        @VerifiedBy { method = VerificationMethod::'analysis'; }
        objective { verify everyStateOfARecordHasAWayOut; }
    }
}
