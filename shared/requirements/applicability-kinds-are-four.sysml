package ApplicabilityKindsAreFour {
    private import Shared::*;
    private import Traceability::*;

    requirement applicabilityKindsAreFour {
        doc /* The traceability library shall define the applicability of a clause as exactly one of four values: applies, tailored, notApplicable and toDecide. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "4.5"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "A matrix is generated from the values, so tailored and undecided clauses must not be read from prose."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy applicabilityKindsAreFour by toolchain;

    verification def test_applicability_kinds_are_four {
        subject tools : Toolchain;
        objective { verify applicabilityKindsAreFour; }
    }
}
