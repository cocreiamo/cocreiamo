package WeakeningACompliancItemNeedsAFounderDecision {
    private import Shared::*;
    private import Traceability::*;

    requirement weakeningAComplianceItemNeedsAFounderDecision {
        doc /* A change that makes an item stop applying, removes a real evidence
             * of it or removes it from its catalog shall fail the compliance
             * check unless a weakening record names the item and a decision of
             * the founder that names it too. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-frameworks-map-to-one-set-of-controls-and-anima-starts-at-zero-debt"; }
        @Characteristics { type = RequirementType::quality; rationale = "A gate that the gated can lower is no gate."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy weakeningAComplianceItemNeedsAFounderDecision by toolchain;

    verification def test_weakening_a_compliance_item_needs_a_founder_decision {
        subject tools : Toolchain;
        objective { verify weakeningAComplianceItemNeedsAFounderDecision; }
    }
}
