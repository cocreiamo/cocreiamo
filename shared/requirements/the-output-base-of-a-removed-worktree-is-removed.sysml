package TheOutputBaseOfARemovedWorktreeIsRemoved {
    private import Shared::*;
    private import Traceability::*;

    requirement theOutputBaseOfARemovedWorktreeIsRemoved {
        doc /* The tidy task shall expunge the Bazel output base of a worktree
             * before it removes the worktree, and it removes the output bases
             * whose workspace no longer exists unless their server is running. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-worktrees-and-branches-have-a-lifecycle-and-the-disk-has-a-budget"; }
        @Characteristics { type = RequirementType::'functional'; rationale = "The output base of a deleted workspace is orphaned and Bazel never removes it."; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        subject tools : Toolchain;
    }

    satisfy theOutputBaseOfARemovedWorktreeIsRemoved by toolchain;

    verification def test_the_output_base_of_a_removed_worktree_is_removed {
        subject tools : Toolchain;
        objective { verify theOutputBaseOfARemovedWorktreeIsRemoved; }
    }
}
