package ABranchWithoutAPullRequestIsAdoptedOrRemovedByTheNextRunOfItsRecord {
    private import Shared::*;
    private import Traceability::*;

    requirement aBranchWithoutAPullRequestIsAdoptedOrRemovedByTheNextRunOfItsRecord {
        doc /* The next run of a record shall adopt or remove the branch that
             * an earlier run of that record left without a pull request. */
        frame CollidingWork::collidingWork;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day"; }
        @Characteristics { type = RequirementType::functional; rationale = "A publishing job cancelled between the push and the opening leaves a branch that must not be duplicated."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
    }

    satisfy aBranchWithoutAPullRequestIsAdoptedOrRemovedByTheNextRunOfItsRecord by toolchain;

    verification def test_a_branch_without_a_pull_request_is_adopted_or_removed_by_the_next_run_of_its_record {
        subject tools : Toolchain;
        objective { verify aBranchWithoutAPullRequestIsAdoptedOrRemovedByTheNextRunOfItsRecord; }
    }
}
