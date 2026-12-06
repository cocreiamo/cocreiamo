package EveryTestVerifiesRequirement {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R3'> everyTestVerifiesRequirement {
        doc /* Every automated test of the repository shall verify a
             * requirement of the model or be the negative case of one. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-running-tests-standard"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A test tied to no requirement is cost without a reason."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy everyTestVerifiesRequirement by toolchain;

    verification def test_R3_every_test_verifies_a_requirement {
        subject tools : Toolchain;
        objective { verify everyTestVerifiesRequirement; }
    }
}
