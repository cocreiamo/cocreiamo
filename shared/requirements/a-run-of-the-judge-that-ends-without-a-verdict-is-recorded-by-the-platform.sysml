package ARunOfTheJudgeThatEndsWithoutAVerdictIsRecordedByThePlatform {
    private import Shared::*;
    private import Traceability::*;

    requirement aRunOfTheJudgeThatEndsWithoutAVerdictIsRecordedByThePlatform {
        doc /* When a judge run ends without a verdict, the workflow shall
             * record in its own name that the judge did not answer, and write
             * no verdict. */
        frame UnjudgedChange::unjudgedChange;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::functional; rationale = "Nobody writes a verdict in the name of the judge, so the silence is recorded as a fact in the name of the platform."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy aRunOfTheJudgeThatEndsWithoutAVerdictIsRecordedByThePlatform by toolchain;

    verification def test_a_run_of_the_judge_that_ends_without_a_verdict_is_recorded_by_the_platform {
        subject tools : Toolchain;
        objective { verify aRunOfTheJudgeThatEndsWithoutAVerdictIsRecordedByThePlatform; }
    }
}
