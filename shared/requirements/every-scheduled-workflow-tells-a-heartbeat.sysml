package EveryScheduledWorkflowTellsAHeartbeat {
    private import Shared::*;
    private import Traceability::*;

    requirement everyScheduledWorkflowTellsAHeartbeat {
        doc /* A workflow that runs on a schedule shall tell a heartbeat outside the platform that runs it, at the end of a run that went well, through a job that waits for its other jobs and names its own workflow, to a check that code declares with the cron of the workflow, so that a schedule that stops is noticed. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-a-failed-scheduled-run-opens-an-issue"; }
        @Characteristics { type = RequirementType::quality; rationale = "A schedule that the platform disabled fails nothing and opens nothing, so only the absence of a signal tells it."; status = RequirementStatus::proposed; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy everyScheduledWorkflowTellsAHeartbeat by toolchain;

    verification def test_every_scheduled_workflow_tells_a_heartbeat {
        subject tools : Toolchain;
        objective { verify everyScheduledWorkflowTellsAHeartbeat; }
    }
}
