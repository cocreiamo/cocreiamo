package LotTemplatesCarryRequiredFields {
    private import Shared::*;
    private import Traceability::*;

    requirement lotTemplatesCarryRequiredFields {
        doc /* The templates of a brief, of the pull request of a lot, of
             * the close comment, of the judge's review and of the design
             * note of a wave shall carry their required headings, with the
             * line on coverage removed or weakened in the pull request of a
             * lot, the verdict context declared once in the judge's review,
             * and the brief and the roles of the author and the reviewer
             * pointing to the flow of a lot. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-the-flow-of-a-lot-is-written-once"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "The flow of a lot relies on the headings of its templates."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy lotTemplatesCarryRequiredFields by toolchain;

    verification def test_lot_templates_carry_required_fields {
        subject tools : Toolchain;
        objective { verify lotTemplatesCarryRequiredFields; }
    }
}
