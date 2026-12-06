package FormulaExamplesAreCreatable {
    private import Shared::*;
    private import Traceability::*;

    requirement formulaExamplesAreCreatable {
        doc /* Every example of a naming formula shall be proved creatable by
             * creating and deleting it in a scratch repository, or by
             * proving that no name is a path prefix of another. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-naming-is-standardised-by-class-formulas"; }
        @Characteristics { type = RequirementType::quality; rationale = "A formula whose example cannot be created is wrong."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy formulaExamplesAreCreatable by toolchain;

    verification def test_formula_examples_are_creatable {
        subject tools : Toolchain;
        objective { verify formulaExamplesAreCreatable; }
    }
}
