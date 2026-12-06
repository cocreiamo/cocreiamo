package DisabledWorkflowStartsOnlyByHand {
    private import Shared::*;
    private import Traceability::*;

    requirement disabledWorkflowStartsOnlyByHand {
        doc /* A workflow that its first lines mark as disabled shall declare
             * no trigger other than a manual start. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-workflow-security-checks"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A disabled workflow that a push could start would run without its credentials rebound."; }
        frame SecretsAndPipelinesCannotBeTaken::secretsAndPipelinesCannotBeTaken;
        subject tools : Toolchain;
    }

    satisfy disabledWorkflowStartsOnlyByHand by toolchain;

    verification def test_disabled_workflow_starts_only_by_hand {
        subject tools : Toolchain;
        objective { verify disabledWorkflowStartsOnlyByHand; }
    }
}
