package AJudgeRunThatEndsWithoutAVerdictLeavesTheVerdictAtFailure {
    private import Shared::*;
    private import Traceability::*;

    requirement aJudgeRunThatEndsWithoutAVerdictLeavesTheVerdictAtFailure {
        doc /* A judge run that fails or reaches its timeout shall leave the
             * verdict of the judged commit at failure and not at pending. */
        frame UnjudgedChange::unjudgedChange;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-a-lot-is-a-pull-request-judged-by-a-fresh-reader"; }
        @Characteristics { type = RequirementType::functional; rationale = "A lot whose judge did not answer must not wait for ever nor pass."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute judgeTimesOut : ScalarValues::Boolean;
        attribute verdictIsFailure : ScalarValues::Boolean;
        require constraint edgeJudgeTimesOut { judgeTimesOut implies verdictIsFailure }
        attribute judgeRunnerIsLost : ScalarValues::Boolean;
        require constraint edgeJudgeRunnerIsLost { judgeRunnerIsLost implies verdictIsFailure }
        attribute judgeFailsTwice : ScalarValues::Boolean;
        attribute recordIsStoppedForAPerson : ScalarValues::Boolean;
        require constraint edgeJudgeFailsTwice { judgeFailsTwice implies recordIsStoppedForAPerson }
    }

    satisfy aJudgeRunThatEndsWithoutAVerdictLeavesTheVerdictAtFailure by toolchain;

    verification def test_a_judge_run_that_ends_without_a_verdict_leaves_the_verdict_at_failure {
        subject tools : Toolchain;
        objective { verify aJudgeRunThatEndsWithoutAVerdictLeavesTheVerdictAtFailure; }
    }
}
