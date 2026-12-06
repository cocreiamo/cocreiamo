package EveryCheckIsRequirement {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R6'> everyCheckIsRequirement {
        doc /* Every command of the repository's check task shall be
             * the check of a requirement of the model. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-running-tests-standard"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A check outside the model has no source and no verification."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy everyCheckIsRequirement by toolchain;

    verification def test_R6_every_check_is_a_requirement {
        subject tools : Toolchain;
        objective { verify everyCheckIsRequirement; }
    }
}
