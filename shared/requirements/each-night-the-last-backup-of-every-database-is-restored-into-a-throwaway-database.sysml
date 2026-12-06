package EachNightTheLastBackupOfEveryDatabaseIsRestoredIntoAThrowawayDatabase {
    private import Shared::*;
    private import Traceability::*;

    requirement eachNightTheLastBackupOfEveryDatabaseIsRestoredIntoAThrowawayDatabase {
        doc /* Each night the checks shall restore the last backup of every database into a throwaway database that exists only for the check. */
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-four-levels-anima-is-the-instance-an-app-is-a-database"; }
        @Characteristics { type = RequirementType::quality; rationale = "A backup that was never restored is not a backup."; status = RequirementStatus::proposed; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : BackupService;
    }

    satisfy eachNightTheLastBackupOfEveryDatabaseIsRestoredIntoAThrowawayDatabase by backups;

    verification def test_each_night_the_last_backup_of_every_database_is_restored_into_a_throwaway_database {
        subject tools : BackupService;
        objective { verify eachNightTheLastBackupOfEveryDatabaseIsRestoredIntoAThrowawayDatabase; }
    }
}
