package AStackedPullRequestRunsOnlyTheChecksOfWhatItTouches {
    private import Shared::*;
    private import Traceability::*;

    requirement aStackedPullRequestRunsOnlyTheChecksOfWhatItTouches {
        doc /* A job of a workflow started by a pull request whose base is
             * not the default branch shall run only when it is declared as a
             * check of the folders the change touches; its condition, or the
             * workflow taking pull requests only into the default branch,
             * skips every other job. The merge queue and a push run every
             * job. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-10-ci-downloads-are-cached-by-design"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Stacked pull requests push often, and a full run for each exhausts the hourly allowance of the GitHub API that every workflow of the repository shares."; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        subject tools : Toolchain;
    }

    satisfy aStackedPullRequestRunsOnlyTheChecksOfWhatItTouches by toolchain;

    verification def test_a_stacked_pull_request_runs_only_the_checks_of_what_it_touches {
        subject tools : Toolchain;
        objective { verify aStackedPullRequestRunsOnlyTheChecksOfWhatItTouches; }
    }
}
