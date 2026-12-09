package WorkflowsNeverRunOnPullRequestTarget {
    private import Shared::*;
    private import Traceability::*;

    requirement workflowsNeverRunOnPullRequestTarget {
        doc /* No workflow shall run on the pull_request_target event. */
        frame UntrustedInstruction::untrustedInstruction;
        frame StolenCredential::stolenCredential;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-workflow-security-checks"; }
        @Characteristics { type = RequirementType::quality; rationale = "That event runs with a secret on code a stranger wrote."; priority = Priority::essential; stability = Stability::stable; }
        frame SecretsAndPipelinesCannotBeTaken::secretsAndPipelinesCannotBeTaken;
        subject tools : Toolchain;
    }

    satisfy workflowsNeverRunOnPullRequestTarget by toolchain;

    verification def test_workflows_never_run_on_pull_request_target {
        subject tools : Toolchain;
        objective { verify workflowsNeverRunOnPullRequestTarget; }
    }
}
