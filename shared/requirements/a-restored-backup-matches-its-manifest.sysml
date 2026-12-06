package ARestoredBackupMatchesItsManifest {
    private import Shared::*;
    private import Traceability::*;

    requirement aRestoredBackupMatchesItsManifest {
        doc /* The check of a restored backup shall confirm that the database starts, that its schemas and row counts equal those of the manifest of the backup and that it answers the queries that the manifest lists. */
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-four-levels-anima-is-the-instance-an-app-is-a-database"; }
        @Characteristics { type = RequirementType::quality; rationale = "A restored database that starts but differs from its backup proves nothing."; status = RequirementStatus::proposed; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : BackupService;
    }

    satisfy aRestoredBackupMatchesItsManifest by backups;

    verification def test_a_restored_backup_matches_its_manifest {
        subject tools : BackupService;
        objective { verify aRestoredBackupMatchesItsManifest; }
    }
}
