package NoTwoRequirementsSetDifferentValuesOfOneThreshold {
    private import Shared::*;
    private import Traceability::*;

    requirement noTwoRequirementsSetDifferentValuesOfOneThreshold {
        doc /* The set check shall fault two requirements that set one threshold name to different values or units, and a minimum above the maximum of the same name. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "5.2.6"; }
        @Characteristics { type = RequirementType::quality; rationale = "Two requirements that disagree on a limit cannot both be met, and a reader cannot tell which one holds."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy noTwoRequirementsSetDifferentValuesOfOneThreshold by toolchain;

    verification def test_no_two_requirements_set_different_values_of_one_threshold {
        subject tools : Toolchain;
        objective { verify noTwoRequirementsSetDifferentValuesOfOneThreshold; }
    }
}
