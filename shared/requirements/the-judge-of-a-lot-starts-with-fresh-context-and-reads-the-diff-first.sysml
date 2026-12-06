package TheJudgeOfALotStartsWithFreshContextAndReadsTheDiffFirst {
    private import Shared::*;
    private import Traceability::*;

    requirement theJudgeOfALotStartsWithFreshContextAndReadsTheDiffFirst {
        doc /* The judge of a lot shall start with fresh context, not be the author of the lot and read the tasks and the diff before the body of the pull request of the author. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-a-lot-is-a-pull-request-judged-by-a-fresh-reader"; }
        @Characteristics { type = RequirementType::quality; rationale = "A reader that shares the author's context shares the author's blind spots."; status = RequirementStatus::proposed; }
        frame WhoeverJudgesAChangeIsIndependentOfWhoeverWroteIt::whoeverJudgesAChangeIsIndependentOfWhoeverWroteIt;
        subject tools : Toolchain;
    }

    satisfy theJudgeOfALotStartsWithFreshContextAndReadsTheDiffFirst by toolchain;

    verification def test_the_judge_of_a_lot_starts_with_fresh_context_and_reads_the_diff_first {
        subject tools : Toolchain;
        objective { verify theJudgeOfALotStartsWithFreshContextAndReadsTheDiffFirst; }
    }
}
