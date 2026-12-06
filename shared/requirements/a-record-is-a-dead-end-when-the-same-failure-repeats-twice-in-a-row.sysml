package ARecordIsADeadEndWhenTheSameFailureRepeatsTwiceInARow {
    private import Shared::*;
    private import Traceability::*;

    requirement aRecordIsADeadEndWhenTheSameFailureRepeatsTwiceInARow {
        doc /* The planning step shall stop a record as a dead end and return
             * it to the founder with its signal when the same failure occurred
             * in two attempts in a row. */
        frame UnstoppableAgent::unstoppableAgent;
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::functional; rationale = "A failure that repeats is not a matter of chance and a third attempt would spend the budget on it."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy aRecordIsADeadEndWhenTheSameFailureRepeatsTwiceInARow by toolchain;

    verification def test_a_record_is_a_dead_end_when_the_same_failure_repeats_twice_in_a_row {
        subject tools : Toolchain;
        objective { verify aRecordIsADeadEndWhenTheSameFailureRepeatsTwiceInARow; }
    }
}
