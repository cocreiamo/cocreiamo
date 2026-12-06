package EveryTaskScriptCarriesADescription {
    private import Shared::*;
    private import Traceability::*;

    requirement everyTaskScriptCarriesADescription {
        doc /* Every task script shall carry a description line. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell"; }
        @Characteristics { type = RequirementType::quality; rationale = "A task without a description is not listed with its purpose, so nobody can choose it."; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy everyTaskScriptCarriesADescription by toolchain;

    verification def test_every_task_script_carries_a_description {
        subject tools : Toolchain;
        objective { verify everyTaskScriptCarriesADescription; }
    }
}
