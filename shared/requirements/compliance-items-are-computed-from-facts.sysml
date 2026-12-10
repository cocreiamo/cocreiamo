package ComplianceItemsAreComputedFromFacts {
    private import Shared::*;
    private import Traceability::*;

    requirement complianceItemsAreComputedFromFacts {
        doc /* Every item of every adopted catalog shall map to one control of
             * the organization's single set, every control shall carry a typed
             * condition over the facts of the organization and an evidence link
             * of a declared kind in the shape of that kind, and no item or
             * control shall carry a status, an applicability or an exception
             * written by hand: both are computed at each run. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-frameworks-map-to-one-set-of-controls-and-anima-starts-at-zero-debt"; }
        @Characteristics { type = RequirementType::quality; rationale = "A status set by hand once stays true when the facts change; only a computed one notices."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy complianceItemsAreComputedFromFacts by toolchain;

    verification def test_compliance_items_are_computed_from_facts {
        subject tools : Toolchain;
        objective { verify complianceItemsAreComputedFromFacts; }
    }

    verification def test_committed_compliance_model_holds_its_contract {
        subject tools : Toolchain;
        objective { verify complianceItemsAreComputedFromFacts; }
    }
}
