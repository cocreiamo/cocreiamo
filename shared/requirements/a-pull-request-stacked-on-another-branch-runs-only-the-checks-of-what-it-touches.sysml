package APullRequestStackedOnAnotherBranchRunsOnlyTheChecksOfWhatItTouches {
    private import Shared::*;
    private import Traceability::*;

    requirement aPullRequestStackedOnAnotherBranchRunsOnlyTheChecksOfWhatItTouches {
        doc /* Every job of a workflow that a pull request starts shall run
             * for a pull request whose base is not the default branch only
             * when it is declared as a check of the folders the change
             * touches; any other job shall be skipped for it, by its
             * condition or by the workflow taking pull requests only into
             * the default branch. The merge queue and a push run every
             * job. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-10-ci-downloads-are-cached-by-design"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Stacked pull requests push often, and a full run for each exhausts the hourly allowance of the GitHub API that every workflow of the repository shares."; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        subject tools : Toolchain;
    }

    satisfy aPullRequestStackedOnAnotherBranchRunsOnlyTheChecksOfWhatItTouches by toolchain;

    verification def test_a_pull_request_stacked_on_another_branch_runs_only_the_checks_of_what_it_touches {
        subject tools : Toolchain;
        objective { verify aPullRequestStackedOnAnotherBranchRunsOnlyTheChecksOfWhatItTouches; }
    }
}
