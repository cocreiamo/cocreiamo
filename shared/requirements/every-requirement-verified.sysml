package EveryRequirementVerified {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R2'> everyRequirementVerified {
        doc /* Every requirement of the model shall have at least one
             * verification, each an automated test of the same name or
             * listed as pending. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-running-tests-standard"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A requirement without a verification is not known to hold."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy everyRequirementVerified by toolchain;

    verification def test_R2_every_requirement_verified {
        subject tools : Toolchain;
        objective { verify everyRequirementVerified; }
    }
}
