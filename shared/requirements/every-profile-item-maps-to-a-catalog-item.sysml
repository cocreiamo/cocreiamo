package EveryProfileItemMapsToACatalogItem {
    private import Shared::*;
    private import Traceability::*;

    requirement everyProfileItemMapsToACatalogItem {
        doc /* Every item that a layer or a trait selects shall name a catalog that exists and an item of that catalog, so that every obligation it brings has one control and one evidence to answer it. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-frameworks-map-to-one-set-of-controls-and-anima-starts-at-zero-debt"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "A profile item that maps to no catalog item is an obligation no control answers and no report counts."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy everyProfileItemMapsToACatalogItem by toolchain;

    verification def test_every_profile_item_maps_to_a_catalog_item {
        subject tools : Toolchain;
        objective { verify everyProfileItemMapsToACatalogItem; }
    }
}
