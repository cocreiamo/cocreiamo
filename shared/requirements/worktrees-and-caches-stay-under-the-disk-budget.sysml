package WorktreesAndCachesStayUnderTheDiskBudget {
    private import Shared::*;
    private import Traceability::*;

    requirement worktreesAndCachesStayUnderTheDiskBudget {
        doc /* The disk check shall report what the worktrees and the Bazel
             * caches use and fail when the total is over the budget of this
             * requirement, and the start of a session runs it. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-worktrees-and-branches-have-a-lifecycle-and-the-disk-has-a-budget"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A full disk stops every session at once."; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        subject tools : Toolchain;
        // The most gigabytes the linked worktrees and the Bazel caches use together. 60 is the copilot's
        // proposal of 2026-12-09 for a disk of 467 GB, to be corrected by the founder.
        attribute maxGigabytesOfWorktreesAndCaches : ScalarValues::Integer = 60;
    }

    satisfy worktreesAndCachesStayUnderTheDiskBudget by toolchain;

    verification def test_worktrees_and_caches_stay_under_the_disk_budget {
        subject tools : Toolchain;
        objective { verify worktreesAndCachesStayUnderTheDiskBudget; }
    }
}
