package ARunThatChangesNothingOpensNoPullRequest {
    private import Shared::*;
    private import Traceability::*;

    requirement aRunThatChangesNothingOpensNoPullRequest {
        doc /* The job that publishes the branch of an agent shall, for a run
             * whose artifact holds no change, open no pull request and write
             * that in the Log of the record. */
        frame CollidingWork::collidingWork;
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day"; }
        @Characteristics { type = RequirementType::functional; rationale = "An empty pull request spends a judge run and hides that the run did nothing."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy aRunThatChangesNothingOpensNoPullRequest by toolchain;

    verification def test_a_run_that_changes_nothing_opens_no_pull_request {
        subject tools : Toolchain;
        objective { verify aRunThatChangesNothingOpensNoPullRequest; }
    }
}
