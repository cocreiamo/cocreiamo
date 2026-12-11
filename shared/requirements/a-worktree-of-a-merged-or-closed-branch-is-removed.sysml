package AWorktreeOfAMergedOrClosedBranchIsRemoved {
    private import Shared::*;
    private import Traceability::*;

    requirement aWorktreeOfAMergedOrClosedBranchIsRemoved {
        doc /* The tidy task shall remove a worktree and its local branch when
             * the remote branch is gone or the pull request of the branch is
             * merged or closed. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-worktrees-and-branches-have-a-lifecycle-and-the-disk-has-a-budget"; }
        @Characteristics { type = RequirementType::'functional'; rationale = "A worktree without a lifecycle stays for ever and its branch with it."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy aWorktreeOfAMergedOrClosedBranchIsRemoved by toolchain;

    verification def test_a_worktree_of_a_merged_or_closed_branch_is_removed {
        subject tools : Toolchain;
        objective { verify aWorktreeOfAMergedOrClosedBranchIsRemoved; }
    }
}
