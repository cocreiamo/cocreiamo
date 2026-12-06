package WorkBranchesAreShortLived {
    private import Shared::*;
    private import Traceability::*;

    requirement workBranchesAreShortLived {
        doc /* The weekly check shall report every work branch of the
             * remote whose last commit is older than the limit of this
             * requirement, and deletes none. */
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-branch-governance-and-the-doubtful-cases-of-the-night"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A long-lived branch is an integration that is postponed and a conflict that grows; unfinished work that is merged sits behind a flag."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
        // The most days since the last commit of a work branch. 2 is the
        // value the founder approved on 2026-12-04, an assumption to be
        // corrected by the first weekly reports.
        attribute maxDaysWorkBranch : ScalarValues::Integer = 2;
    }

    satisfy workBranchesAreShortLived by toolchain;

    verification def test_work_branches_are_short_lived {
        subject tools : Toolchain;
        objective { verify workBranchesAreShortLived; }
    }
}
