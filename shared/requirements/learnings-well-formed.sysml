package LearningsWellFormed {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R17'> learningsWellFormed {
        doc /* Every learning of the register, and the template of a
             * learning, shall carry the required fields, a role as
             * observer, a proposed home of a known kind and a valid
             * status. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-nothing-left-to-memory"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "Tools sort and promote learnings by their fields."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy learningsWellFormed by toolchain;

    verification def test_R17_learnings_well_formed {
        subject tools : Toolchain;
        objective { verify learningsWellFormed; }
    }
}
