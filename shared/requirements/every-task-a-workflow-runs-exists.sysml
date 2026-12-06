package EveryTaskAWorkflowRunsExists {
    private import Shared::*;
    private import Traceability::*;

    requirement everyTaskAWorkflowRunsExists {
        doc /* Every task that a workflow runs, by a command of a step or by the task
             * it asks of the reusable check workflow, shall exist in the folder it
             * names or the folder the step runs in. A task name built from a variable
             * is not read, and is for the reviewer. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-components-are-released-independently-from-their-own-green"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A workflow that names a missing task fails only when it runs, after the merge: the promotion of every component failed so for a day."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy everyTaskAWorkflowRunsExists by toolchain;

    verification def test_every_task_a_workflow_runs_exists {
        subject tools : Toolchain;
        objective { verify everyTaskAWorkflowRunsExists; }
    }
}
