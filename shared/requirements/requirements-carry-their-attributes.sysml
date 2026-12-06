package RequirementsCarryTheirAttributes {
    private import Shared::*;
    private import Traceability::*;

    requirement requirementsCarryTheirAttributes {
        doc /* The trace check shall fault a requirement attribute that is malformed, including a priority, a stability or a status outside its values and a risk that names no risk record, and in a repository that opts in a requirement without a rationale or a type. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "5.2.8"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Why a requirement exists and what kind it is must be read from the requirement itself."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy requirementsCarryTheirAttributes by toolchain;

    verification def test_requirements_carry_their_attributes {
        subject tools : Toolchain;
        objective { verify requirementsCarryTheirAttributes; }
    }
}
