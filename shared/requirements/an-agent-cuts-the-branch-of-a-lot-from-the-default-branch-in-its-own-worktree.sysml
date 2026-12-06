package AnAgentCutsTheBranchOfALotFromTheDefaultBranchInItsOwnWorktree {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentCutsTheBranchOfALotFromTheDefaultBranchInItsOwnWorktree {
        doc /* An agent shall cut the branch of a lot from the default branch, never from another lot, and work in a worktree of its own, never in the main checkout. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-lots-are-large-and-independent-by-files"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Lots that build on one another cannot be judged or merged alone."; status = RequirementStatus::proposed; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy anAgentCutsTheBranchOfALotFromTheDefaultBranchInItsOwnWorktree by toolchain;

    verification def test_an_agent_cuts_the_branch_of_a_lot_from_the_default_branch_in_its_own_worktree {
        subject tools : Toolchain;
        objective { verify anAgentCutsTheBranchOfALotFromTheDefaultBranchInItsOwnWorktree; }
    }
}
