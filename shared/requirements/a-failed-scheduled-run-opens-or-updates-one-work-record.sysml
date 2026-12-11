package AFailedScheduledRunOpensOrUpdatesOneWorkRecord {
    private import Shared::*;
    private import Traceability::*;

    requirement aFailedScheduledRunOpensOrUpdatesOneWorkRecord {
        doc /* A scheduled run that fails shall open a work record through a pull request, or update the open one, naming what failed and linking the run, through a job that every workflow with a schedule holds, waiting for its other jobs and running whatever they did. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-a-failed-scheduled-run-opens-an-issue"; }
        @Characteristics { type = RequirementType::quality; rationale = "A scheduled failure that opens nothing is seen by nobody."; status = RequirementStatus::proposed; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy aFailedScheduledRunOpensOrUpdatesOneWorkRecord by toolchain;

    verification def test_a_failed_scheduled_run_opens_or_updates_one_work_record {
        subject tools : Toolchain;
        objective { verify aFailedScheduledRunOpensOrUpdatesOneWorkRecord; }
    }
}
