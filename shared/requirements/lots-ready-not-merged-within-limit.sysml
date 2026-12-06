package LotsReadyNotMergedWithinLimit {
    private import Shared::*;
    private import Traceability::*;

    requirement lotsReadyNotMergedWithinLimit {
        doc /* The status of the lots shall hold the launch of a lot
             * while more pull requests are ready or reviewed and not
             * merged than the limit of this requirement. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-the-pull-rule-limit-is-six"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Too many lots ready and not merged hide the merge queue's limit."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
        // Pull requests ready or reviewed and not yet merged, above
        // which no lot is launched: integration is the limit. The
        // founder asked on 2026-11-29 for at least 6 (it was 2); 6 is
        // the value chosen for now, an unverified assumption to be
        // corrected by the close comments. No ceiling on lots being
        // written is declared: with hosted verification the
        // workstation does not bound them. Evidence of 2026-11-29: six lots ran with the load
        // at 1.4 on 16 cores, no container running, and 5 of the 60
        // hosted jobs of the plan in use.
        attribute maxReadyNotMerged : ScalarValues::Integer = 6;
    }

    satisfy lotsReadyNotMergedWithinLimit by toolchain;

    verification def test_lots_ready_not_merged_within_limit {
        subject tools : Toolchain;
        objective { verify lotsReadyNotMergedWithinLimit; }
    }
}
