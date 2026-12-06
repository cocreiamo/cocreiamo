package WorkflowsSecure {
    private import Shared::*;
    private import Traceability::*;

    requirement <'R9'> workflowsSecure {
        doc /* Every workflow shall pass the security audit of
             * workflows: no unpinned action, no excessive permission,
             * no injection. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-workflow-security-checks"; }
        @Characteristics { type = RequirementType::quality; rationale = "The audit finds unpinned actions and injections before they ship."; }
        frame SecretsAndPipelinesCannotBeTaken::secretsAndPipelinesCannotBeTaken;
        subject tools : Toolchain;
    }

    satisfy workflowsSecure by toolchain;

    verification def test_R9_workflows_secure {
        subject tools : Toolchain;
        objective { verify workflowsSecure; }
    }
}
