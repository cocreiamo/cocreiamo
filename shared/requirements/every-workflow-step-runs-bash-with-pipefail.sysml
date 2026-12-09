package EveryWorkflowStepRunsBashWithPipefail {
    private import Shared::*;
    private import Traceability::*;

    requirement everyWorkflowStepRunsBashWithPipefail {
        doc /* Every workflow shall declare at the top `defaults: run: shell: bash`, and no job or step shall name a shell without pipefail, so that a failure on the left of a pipe fails the step. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-workflow-security-checks"; }
        @Characteristics { type = RequirementType::quality; rationale = "A step with no shell runs bash -e without pipefail, so a failed task piped to tee passes and a check that ran nothing reports success."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        assume constraint aStepWithNoShellRunsBashWithoutPipefail { doc /* The hosting platform runs a step with no shell as bash -e and a step with the shell bash as bash with pipefail. */ }
        subject tools : Toolchain;
    }

    satisfy everyWorkflowStepRunsBashWithPipefail by toolchain;

    verification def test_every_workflow_step_runs_bash_with_pipefail {
        subject tools : Toolchain;
        objective { verify everyWorkflowStepRunsBashWithPipefail; }
    }
}
