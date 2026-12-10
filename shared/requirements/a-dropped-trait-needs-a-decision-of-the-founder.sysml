package ADroppedTraitNeedsADecisionOfTheFounder {
    private import Shared::*;
    private import Traceability::*;

    requirement aDroppedTraitNeedsADecisionOfTheFounder {
        doc /* A change that drops from a thing a trait that brought obligations at the base revision shall fail unless the thing removes that trait under a decision record of the founder, so that obligations cannot be made to disappear by editing the traits. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-frameworks-map-to-one-set-of-controls-and-anima-starts-at-zero-debt"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "Removing a trait is the cheapest way to make an obligation vanish; it is the founder's call."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy aDroppedTraitNeedsADecisionOfTheFounder by toolchain;

    verification def test_a_dropped_trait_needs_a_decision_of_the_founder {
        subject tools : Toolchain;
        objective { verify aDroppedTraitNeedsADecisionOfTheFounder; }
    }
}
