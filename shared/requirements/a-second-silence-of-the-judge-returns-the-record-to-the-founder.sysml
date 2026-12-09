package ASecondSilenceOfTheJudgeReturnsTheRecordToTheFounder {
    private import Shared::*;
    private import Traceability::*;

    requirement aSecondSilenceOfTheJudgeReturnsTheRecordToTheFounder {
        doc /* The dispatcher shall return the record to the founder, with the
             * last error seen, when the judge is silent a second time for the
             * same head commit. */
        frame UnjudgedChange::unjudgedChange;
        frame UnstoppableAgent::unstoppableAgent;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::functional; rationale = "Two silences are no longer chance and the record must not wait for ever."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy aSecondSilenceOfTheJudgeReturnsTheRecordToTheFounder by toolchain;

    verification def test_a_second_silence_of_the_judge_returns_the_record_to_the_founder {
        subject tools : Toolchain;
        objective { verify aSecondSilenceOfTheJudgeReturnsTheRecordToTheFounder; }
    }
}
