package AWorktreeChecksOutNoThirdPartyUnlessAsked {
    private import Shared::*;
    private import Traceability::*;

    requirement aWorktreeChecksOutNoThirdPartyUnlessAsked {
        doc /* A new linked worktree shall check out every tracked top-level
             * folder except third_party/ through a sparse checkout in cone
             * mode, with one command to include a folder of third_party/, and
             * the main checkout and a worktree already sparse stay as they
             * are. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-worktrees-and-branches-have-a-lifecycle-and-the-disk-has-a-budget"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Each of some forty worktrees holding a full copy of the forks filled the disk of the founder; the forks are needed by few changes."; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        subject tools : Toolchain;
    }

    satisfy aWorktreeChecksOutNoThirdPartyUnlessAsked by toolchain;

    verification def test_a_worktree_checks_out_no_third_party_unless_asked {
        subject tools : Toolchain;
        objective { verify aWorktreeChecksOutNoThirdPartyUnlessAsked; }
    }
}
