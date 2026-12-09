package ARecordIsADeadEndWhenAnAttemptPassesNoFurtherCheck {
    private import Shared::*;
    private import Traceability::*;

    requirement aRecordIsADeadEndWhenAnAttemptPassesNoFurtherCheck {
        doc /* The planning step shall stop a record as a dead end and return
             * it to the founder with its signal when an attempt makes no check
             * pass that did not pass before. */
        frame UnstoppableAgent::unstoppableAgent;
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::functional; rationale = "An attempt that moves no check has not moved toward the end of the record."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy aRecordIsADeadEndWhenAnAttemptPassesNoFurtherCheck by toolchain;

    verification def test_a_record_is_a_dead_end_when_an_attempt_passes_no_further_check {
        subject tools : Toolchain;
        objective { verify aRecordIsADeadEndWhenAnAttemptPassesNoFurtherCheck; }
    }
}
