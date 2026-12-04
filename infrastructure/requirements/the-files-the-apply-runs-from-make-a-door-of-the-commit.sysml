package TheFilesTheApplyRunsFromMakeADoorOfTheCommit {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement theFilesTheApplyRunsFromMakeADoorOfTheCommit {
        doc /* A commit that changes the files the apply runs from, the door
             * list or the approval switch shall need the maintainer. */
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-one-way-doors"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The pipeline must not approve a change to its own rules."; }
        subject repo : Repository;
    }

    satisfy theFilesTheApplyRunsFromMakeADoorOfTheCommit by infrastructure.repository;

    verification def test_the_files_the_apply_runs_from_make_a_door_of_the_commit {
        subject repo : Repository;
        objective { verify theFilesTheApplyRunsFromMakeADoorOfTheCommit; }
    }
}
