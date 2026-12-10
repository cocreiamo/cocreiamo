package AnItemThatStartsToApplyHoldsTheChange {
    private import Shared::*;
    private import Traceability::*;

    requirement anItemThatStartsToApplyHoldsTheChange {
        doc /* A change that makes an item apply that did not apply on its base,
             * or that adds an item of a new version of a catalog, shall fail the
             * compliance check while the item is neither met nor excepted,
             * naming the item and what to do. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-frameworks-map-to-one-set-of-controls-and-anima-starts-at-zero-debt"; }
        @Characteristics { type = RequirementType::quality; rationale = "When a fact changes, the change that brings it is the moment the new duty is cheapest to see."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy anItemThatStartsToApplyHoldsTheChange by toolchain;

    verification def test_an_item_that_starts_to_apply_holds_the_change {
        subject tools : Toolchain;
        objective { verify anItemThatStartsToApplyHoldsTheChange; }
    }
}
