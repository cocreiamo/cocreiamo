package AnAgentWorktreeIsRemovedWhenItsWorkIsPushedAndItsPullRequestIsMergedOrClosed {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentWorktreeIsRemovedWhenItsWorkIsPushedAndItsPullRequestIsMergedOrClosed {
        doc /* The tidy task shall remove the worktree of an agent, locked by
             * the agent tool, when the process named in the lock has ended,
             * its work is on the remote and its pull request is merged or
             * closed; a lock of anything else, or of a process still running,
             * is never released. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-worktrees-and-branches-have-a-lifecycle-and-the-disk-has-a-budget"; }
        @Characteristics { type = RequirementType::'functional'; rationale = "The branch of an agent has no upstream, so no remote branch ever goes and the old rule never removed it."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy anAgentWorktreeIsRemovedWhenItsWorkIsPushedAndItsPullRequestIsMergedOrClosed by toolchain;

    verification def test_an_agent_worktree_is_removed_when_its_work_is_pushed_and_its_pull_request_is_merged_or_closed {
        subject tools : Toolchain;
        objective { verify anAgentWorktreeIsRemovedWhenItsWorkIsPushedAndItsPullRequestIsMergedOrClosed; }
    }
}
