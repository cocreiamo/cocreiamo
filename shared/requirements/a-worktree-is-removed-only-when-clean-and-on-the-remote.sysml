package AWorktreeIsRemovedOnlyWhenCleanAndOnTheRemote {
    private import Shared::*;
    private import Traceability::*;

    requirement aWorktreeIsRemovedOnlyWhenCleanAndOnTheRemote {
        doc /* The tidy task shall remove a worktree only when it holds no
             * uncommitted change and its HEAD is contained in a branch of the
             * remote, and it never forces a removal. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-worktrees-and-branches-have-a-lifecycle-and-the-disk-has-a-budget"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A removal that loses work costs more than the disk it frees."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy aWorktreeIsRemovedOnlyWhenCleanAndOnTheRemote by toolchain;

    verification def test_a_worktree_is_removed_only_when_clean_and_on_the_remote {
        subject tools : Toolchain;
        objective { verify aWorktreeIsRemovedOnlyWhenCleanAndOnTheRemote; }
    }
}
