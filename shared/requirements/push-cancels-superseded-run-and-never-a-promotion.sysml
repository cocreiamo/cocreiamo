package PushCancelsSupersededRunAndNeverAPromotion {
    private import Shared::*;
    private import Traceability::*;

    requirement pushCancelsSupersededRunAndNeverAPromotion {
        doc /* A new push shall cancel the superseded commit-moment and
             * review-moment run of the same branch, while a workflow that
             * applies or releases never cancels a run in progress. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-hosted-first-verification"; }
        @Characteristics { type = RequirementType::quality; rationale = "A superseded run wastes runners, but a cancelled promotion is unsafe."; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        subject tools : Toolchain;
    }

    satisfy pushCancelsSupersededRunAndNeverAPromotion by toolchain;

    verification def test_push_cancels_superseded_run_and_never_a_promotion {
        subject tools : Toolchain;
        objective { verify pushCancelsSupersededRunAndNeverAPromotion; }
    }
}
