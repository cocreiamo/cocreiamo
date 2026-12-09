package WorkflowsDeclareMinimalPermissions {
    private import Shared::*;
    private import Traceability::*;

    requirement workflowsDeclareMinimalPermissions {
        doc /* Every workflow shall declare its permissions at the top, and
             * every job its own, each as a mapping and never as read-all or
             * write-all. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-workflow-security-checks"; }
        @Characteristics { type = RequirementType::quality; rationale = "A workflow holds only the permissions it needs."; }
        frame SecretsAndPipelinesCannotBeTaken::secretsAndPipelinesCannotBeTaken;
        subject tools : Toolchain;
    }

    satisfy workflowsDeclareMinimalPermissions by toolchain;

    verification def test_workflows_declare_minimal_permissions {
        subject tools : Toolchain;
        objective { verify workflowsDeclareMinimalPermissions; }
    }
}
