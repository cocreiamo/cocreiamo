package EveryTrackedRegulationIsReviewedByItsDate {
    private import Shared::*;
    private import Traceability::*;

    requirement everyTrackedRegulationIsReviewedByItsDate {
        doc /* Every regulation of the regulatory watch shall carry a next review date that has not passed and shall feed only layers and traits that exist, so that finding the compliance that applies is done on a schedule. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-frameworks-map-to-one-set-of-controls-and-anima-starts-at-zero-debt"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "A regulation whose review has passed may have changed without the traits it feeds following it."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy everyTrackedRegulationIsReviewedByItsDate by toolchain;

    verification def test_every_tracked_regulation_is_reviewed_by_its_date {
        subject tools : Toolchain;
        objective { verify everyTrackedRegulationIsReviewedByItsDate; }
    }
}
