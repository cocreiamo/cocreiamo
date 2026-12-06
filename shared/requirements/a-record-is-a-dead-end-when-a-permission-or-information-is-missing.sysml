package ARecordIsADeadEndWhenAPermissionOrInformationIsMissing {
    private import Shared::*;
    private import Traceability::*;

    requirement aRecordIsADeadEndWhenAPermissionOrInformationIsMissing {
        doc /* The planning step shall stop a record as a dead end and return
             * it to the founder with its signal when a permission or a piece
             * of information that the agent cannot obtain is missing. */
        frame UnstoppableAgent::unstoppableAgent;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::functional; rationale = "An agent that guesses what it cannot obtain acts on its own invention."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy aRecordIsADeadEndWhenAPermissionOrInformationIsMissing by toolchain;

    verification def test_a_record_is_a_dead_end_when_a_permission_or_information_is_missing {
        subject tools : Toolchain;
        objective { verify aRecordIsADeadEndWhenAPermissionOrInformationIsMissing; }
    }
}
