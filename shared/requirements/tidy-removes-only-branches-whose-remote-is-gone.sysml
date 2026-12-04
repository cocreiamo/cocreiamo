package TidyRemovesOnlyBranchesWhoseRemoteIsGone {
    private import Shared::*;
    private import Traceability::*;

    requirement tidyRemovesOnlyBranchesWhoseRemoteIsGone {
        doc /* The tidy task shall remove only the local branches whose remote
             * branch is gone, and never the checked-out branch. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A tidy that removes a live branch loses unmerged work."; }
        subject tools : Toolchain;
    }

    satisfy tidyRemovesOnlyBranchesWhoseRemoteIsGone by toolchain;

    verification def test_tidy_removes_only_branches_whose_remote_is_gone {
        subject tools : Toolchain;
        objective { verify tidyRemovesOnlyBranchesWhoseRemoteIsGone; }
    }

    verification def test_tidy_removes_only_branches_whose_remote_is_gone_checked_out_branch {
        subject tools : Toolchain;
        objective { verify tidyRemovesOnlyBranchesWhoseRemoteIsGone; }
    }
}
