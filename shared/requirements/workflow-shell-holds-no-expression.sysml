package WorkflowShellHoldsNoExpression {
    private import Shared::*;
    private import Traceability::*;

    requirement workflowShellHoldsNoExpression {
        doc /* No step that runs a shell or a script of the github-script
             * action shall hold an expression of the workflow language:
             * what a step needs from the context arrives through its
             * environment. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-workflow-security-checks"; }
        @Characteristics { type = RequirementType::quality; rationale = "An expression in a shell step is an injection point."; }
        frame SecretsAndPipelinesCannotBeTaken::secretsAndPipelinesCannotBeTaken;
        subject tools : Toolchain;
    }

    satisfy workflowShellHoldsNoExpression by toolchain;

    verification def test_workflow_shell_holds_no_expression {
        subject tools : Toolchain;
        objective { verify workflowShellHoldsNoExpression; }
    }
}
