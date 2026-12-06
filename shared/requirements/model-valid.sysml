package ModelValid {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R1'> modelValid {
        doc /* The requirements model shall be accepted by the validator
             * of the modelling language without an error or a warning. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-running-tests-standard"; }
        @Characteristics { type = RequirementType::quality; rationale = "An invalid model cannot be read by the checks that rely on it."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy modelValid by toolchain;

    verification def test_R1_model_valid {
        subject tools : Toolchain;
        objective { verify modelValid; }
    }
}
