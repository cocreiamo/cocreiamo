package LearningsNotStale {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R20'> learningsNotStale {
        doc /* No learning shall stay captured through more review
             * reports than the limit held by this requirement. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-lead-time-first"; }
        @Characteristics { type = RequirementType::quality; rationale = "A captured learning that is never reviewed is lost."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
        attribute maxPromotionsCaptured : ScalarValues::Integer = 2;
    }

    satisfy learningsNotStale by toolchain;

    verification def test_R20_learnings_not_stale {
        subject tools : Toolchain;
        objective { verify learningsNotStale; }
    }
}
