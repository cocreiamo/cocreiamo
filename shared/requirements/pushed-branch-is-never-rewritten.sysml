package PushedBranchIsNeverRewritten {
    private import Shared::*;
    private import Traceability::*;

    requirement pushedBranchIsNeverRewritten {
        doc /* A branch that has been pushed shall not be force-pushed,
             * rebased or deleted to remove a step; the author fixes a
             * mistake forward and brings a branch up to date by merge. */
        frame CollidingWork::collidingWork;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-a-pushed-branch-is-never-rewritten"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A rewritten branch loses the history others have read."; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        frame RecordsAreNotAltered::recordsAreNotAltered;
        subject tools : Toolchain;
    }

    satisfy pushedBranchIsNeverRewritten by toolchain;

    verification def test_pushed_branch_is_never_rewritten {
        subject tools : Toolchain;
        objective { verify pushedBranchIsNeverRewritten; }
    }
}
