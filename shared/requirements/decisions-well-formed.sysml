package DecisionsWellFormed {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R22'> decisionsWellFormed {
        doc /* Every decision of the founder in the register, and the
             * template of a decision, shall carry the required fields,
             * either the words of the founder or, for a rule that the
             * agents wrote, a source and never both (a record that grants
             * anything carries the words), a role as recorder and a
             * supersession that names a decision of the register. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-rules-are-written-by-the-agents-and-reviewed-by-the-founder"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "Tools and readers rely on the fields of a decision to find its words or source."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy decisionsWellFormed by toolchain;

    verification def test_R22_decisions_well_formed {
        subject tools : Toolchain;
        objective { verify decisionsWellFormed; }
    }
}
