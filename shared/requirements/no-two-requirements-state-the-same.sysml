package NoTwoRequirementsStateTheSame {
    private import Shared::*;
    private import Traceability::*;

    requirement noTwoRequirementsStateTheSame {
        doc /* The set check shall fault two requirements whose statements have a similarity above the threshold of this requirement, measured on the words without case and punctuation. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::clause; 'standard' = "ISO/IEC/IEEE 29148:2018"; clause = "5.2.6"; }
        @Characteristics { type = RequirementType::quality; rationale = "Two statements of one thing drift apart, and then the model contradicts itself."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
        // Includes the difflib ratio of two normalised statements, as a percent; holds on any machine class. Evidence: 2026-12-06, no pair of the 211 requirements reached 90.
        attribute maxStatementSimilarityPercent : ScalarValues::Integer = 92;
    }

    satisfy noTwoRequirementsStateTheSame by toolchain;

    verification def test_no_two_requirements_state_the_same {
        subject tools : Toolchain;
        objective { verify noTwoRequirementsStateTheSame; }
    }
}
