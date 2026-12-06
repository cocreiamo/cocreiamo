package EveryComponentHasTheDeployWorkflowTheDeployTaskStarts {
    private import Shared::*;
    private import Traceability::*;

    requirement everyComponentHasTheDeployWorkflowTheDeployTaskStarts {
        doc /* Every component shall have the deploy workflow that the deploy
             * task starts for its folder. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-components-are-released-independently-from-their-own-green"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A deploy task that names a missing workflow fails at the moment of a deployment."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy everyComponentHasTheDeployWorkflowTheDeployTaskStarts by toolchain;

    verification def test_every_component_has_the_deploy_workflow_the_deploy_task_starts {
        subject tools : Toolchain;
        objective { verify everyComponentHasTheDeployWorkflowTheDeployTaskStarts; }
    }

    verification def test_every_component_has_the_deploy_workflow_the_deploy_task_starts_named_by_the_folder {
        subject tools : Toolchain;
        objective { verify everyComponentHasTheDeployWorkflowTheDeployTaskStarts; }
    }
}
