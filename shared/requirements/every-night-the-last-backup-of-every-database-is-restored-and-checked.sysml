package EveryNightTheLastBackupOfEveryDatabaseIsRestoredAndChecked {
    private import Shared::*;
    private import Traceability::*;

    requirement everyNightTheLastBackupOfEveryDatabaseIsRestoredAndChecked {
        doc /* Each night the checks shall restore the last backup of every database into a throwaway database in the runner and verify that it starts, that its schemas and row counts match the manifest of the backup and that a sample of queries answers. */
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-four-levels-anima-is-the-instance-an-app-is-a-database"; }
        @Characteristics { type = RequirementType::quality; rationale = "A backup that was never restored is not a backup."; status = RequirementStatus::proposed; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy everyNightTheLastBackupOfEveryDatabaseIsRestoredAndChecked by toolchain;

    verification def test_every_night_the_last_backup_of_every_database_is_restored_and_checked {
        subject tools : Toolchain;
        objective { verify everyNightTheLastBackupOfEveryDatabaseIsRestoredAndChecked; }
    }
}
