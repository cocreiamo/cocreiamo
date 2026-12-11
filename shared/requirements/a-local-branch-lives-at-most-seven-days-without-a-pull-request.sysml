package ALocalBranchLivesAtMostSevenDaysWithoutAPullRequest {
    private import Shared::*;
    private import Traceability::*;

    requirement aLocalBranchLivesAtMostSevenDaysWithoutAPullRequest {
        doc /* The tidy task shall remove a local branch with no pull request
             * whose last commit is older than the limit of this requirement
             * when its commits are on the remote, and reports one whose
             * commits are only local. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-worktrees-and-branches-have-a-lifecycle-and-the-disk-has-a-budget"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A branch without a pull request is an integration postponed; 7 days is a proposal that the founder may correct."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
        // The most days since the last commit of a local branch without a pull request. 7 is the copilot's
        // proposal of 2026-12-09, to be corrected by the founder.
        attribute maxDaysLocalBranchWithoutPullRequest : ScalarValues::Integer = 7;
    }

    satisfy aLocalBranchLivesAtMostSevenDaysWithoutAPullRequest by toolchain;

    verification def test_a_local_branch_lives_at_most_seven_days_without_a_pull_request {
        subject tools : Toolchain;
        objective { verify aLocalBranchLivesAtMostSevenDaysWithoutAPullRequest; }
    }
}
