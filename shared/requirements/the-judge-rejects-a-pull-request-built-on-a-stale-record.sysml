package TheJudgeRejectsAPullRequestBuiltOnAStaleRecord {
    private import Shared::*;
    private import Traceability::*;

    requirement theJudgeRejectsAPullRequestBuiltOnAStaleRecord {
        doc /* The judge shall give a blocking finding to a pull request of an
             * agent whose named record version is not the version of its
             * record on the default branch, apart from the log section. */
        frame CollidingWork::collidingWork;
        frame UnjudgedChange::unjudgedChange;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day"; }
        @Characteristics { type = RequirementType::functional; rationale = "A delivery built on a record that has since changed does not answer the present request."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute recordChangedAfterTheRunStarted : ScalarValues::Boolean;
        attribute judgeBlocks : ScalarValues::Boolean;
        require constraint edgeRecordChangedAfterTheRunStarted { recordChangedAfterTheRunStarted implies judgeBlocks }
        attribute onlyTheLogChanged : ScalarValues::Boolean;
        attribute noFindingIsGiven : ScalarValues::Boolean;
        require constraint edgeOnlyTheLogChanged { onlyTheLogChanged implies noFindingIsGiven }
        attribute pullRequestNamesNoVersion : ScalarValues::Boolean;
        require constraint edgePullRequestNamesNoVersion { pullRequestNamesNoVersion implies judgeBlocks }
    }

    satisfy theJudgeRejectsAPullRequestBuiltOnAStaleRecord by toolchain;

    verification def test_the_judge_rejects_a_pull_request_built_on_a_stale_record {
        subject tools : Toolchain;
        objective { verify theJudgeRejectsAPullRequestBuiltOnAStaleRecord; }
    }
}
