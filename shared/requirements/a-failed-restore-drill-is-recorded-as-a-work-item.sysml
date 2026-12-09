package AFailedRestoreDrillIsRecordedAsAWorkItem {
    private import Shared::*;
    private import Traceability::*;

    requirement aFailedRestoreDrillIsRecordedAsAWorkItem {
        doc /* A failed run of the weekly restore drill shall leave an open work item on a branch of its own that names the run, in a pull request that the workflow opens or updates. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-a-failed-scheduled-run-opens-an-issue"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A scheduled check that fails and tells nobody is a check that has stopped."; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy aFailedRestoreDrillIsRecordedAsAWorkItem by toolchain;

    verification def test_a_failed_drill_is_recorded_as_a_work_item_on_a_branch_of_its_own {
        subject tools : Toolchain;
        objective { verify aFailedRestoreDrillIsRecordedAsAWorkItem; }
    }
}
