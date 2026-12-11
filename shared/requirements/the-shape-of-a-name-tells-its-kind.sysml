package TheShapeOfANameTellsItsKind {
    private import Shared::*;
    private import Traceability::*;

    requirement theShapeOfANameTellsItsKind {
        doc /* The naming check shall refuse a command whose name is not an
             * imperative verb and a noun, a query whose name does not start
             * with Get, List or Search, an event whose name does not end with
             * a past participle, a function returning providers not named
             * provide or configure, and a function returning what the
             * injector holds not named inject or get. It checks the shape
             * only, never the meaning. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-10-meaning-is-reviewed-shape-is-checked"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "A shape is syntax, so a machine refuses it at no cost; what a name means is left to the review."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy theShapeOfANameTellsItsKind by toolchain;

    verification def test_the_shape_of_a_name_tells_its_kind {
        subject tools : Toolchain;
        objective { verify theShapeOfANameTellsItsKind; }
    }
}
