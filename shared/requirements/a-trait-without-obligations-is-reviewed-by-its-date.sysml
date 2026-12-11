package ATraitWithoutObligationsIsReviewedByItsDate {
    private import Shared::*;
    private import Traceability::*;

    requirement aTraitWithoutObligationsIsReviewedByItsDate {
        doc /* A trait that selects no catalog item shall carry a review date that has not passed, so that a trait declared before its obligations are mapped is flagged and not forgotten. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-frameworks-map-to-one-set-of-controls-and-anima-starts-at-zero-debt"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "A trait that brings nothing looks like a trait that needs nothing."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy aTraitWithoutObligationsIsReviewedByItsDate by toolchain;

    verification def test_a_trait_without_obligations_is_reviewed_by_its_date {
        subject tools : Toolchain;
        objective { verify aTraitWithoutObligationsIsReviewedByItsDate; }
    }
}
