package ReviewReportPerPromotion {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R19'> reviewReportPerPromotion {
        doc /* For every promotion there shall be a review report that
             * names every standard file that existed at the promotion. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-rules-are-written-by-the-agents-and-reviewed-by-the-founder"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A promotion needs a review of every standard file it covers."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy reviewReportPerPromotion by toolchain;

    verification def test_R19_review_report_per_promotion {
        subject tools : Toolchain;
        objective { verify reviewReportPerPromotion; }
    }
}
