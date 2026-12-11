package ANewWorktreeNeverWritesThirdParty {
    private import Shared::*;
    private import Traceability::*;

    requirement aNewWorktreeNeverWritesThirdParty {
        doc /* The task that adds a worktree shall add it without a checkout,
             * write the sparse patterns, and only then check it out, so that
             * no file of third_party/ is written to the disk; the
             * post-checkout hook stays only for a worktree added another
             * way. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-worktrees-and-branches-have-a-lifecycle-and-the-disk-has-a-budget"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "git worktree add writes the whole tree before the post-checkout hook runs, and a clone without the hook installed never thins it: on 2026-12-11 the worktrees filled the disk to 99% again."; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        subject tools : Toolchain;
    }

    satisfy aNewWorktreeNeverWritesThirdParty by toolchain;

    verification def test_a_new_worktree_never_writes_third_party {
        subject tools : Toolchain;
        objective { verify aNewWorktreeNeverWritesThirdParty; }
    }
}
