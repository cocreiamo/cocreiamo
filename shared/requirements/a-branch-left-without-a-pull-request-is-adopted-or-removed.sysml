package ABranchLeftWithoutAPullRequestIsAdoptedOrRemoved {
    private import Shared::*;
    private import Traceability::*;

    requirement aBranchLeftWithoutAPullRequestIsAdoptedOrRemoved {
        doc /* The next run of a record shall adopt or remove the branch that
             * an earlier run of that record left without a pull request. */
        frame CollidingWork::collidingWork;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day"; }
        @Characteristics { type = RequirementType::functional; rationale = "A publishing job cancelled between the push and the opening leaves a branch that must not be duplicated."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy aBranchLeftWithoutAPullRequestIsAdoptedOrRemoved by toolchain;

    verification def test_a_branch_left_without_a_pull_request_is_adopted_or_removed {
        subject tools : Toolchain;
        objective { verify aBranchLeftWithoutAPullRequestIsAdoptedOrRemoved; }
    }
}
