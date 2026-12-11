package TheRestoreDrillOpensTheLatestBackupWithAnIdentityItWipes {
    private import Shared::*;
    private import Traceability::*;

    requirement theRestoreDrillOpensTheLatestBackupWithAnIdentityItWipes {
        doc /* Once a week the restore drill shall download the latest stored backup of the organization,
             * open it with the age identity read from the secret store, check it as the nightly check does,
             * and remove the identity from the runner when it ends, passed or failed, without printing it. */
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-backup-recovery-point-and-time-are-24-hours"; }
        @Characteristics { type = RequirementType::quality; rationale = "A backup checked only before it is encrypted is not known to be restorable: the key that opens it is the part never tried."; }
        frame BackupsAreProven::backupsAreProven;
        subject tools : BackupService;
    }

    satisfy theRestoreDrillOpensTheLatestBackupWithAnIdentityItWipes by backups;

    verification def test_the_restore_drill_opens_the_latest_backup_with_an_identity_it_wipes {
        subject tools : BackupService;
        objective { verify theRestoreDrillOpensTheLatestBackupWithAnIdentityItWipes; }
    }

    verification def test_the_restore_drill_opens_the_latest_backup_with_an_identity_it_wipes_detects_violation {
        subject tools : BackupService;
        objective { verify theRestoreDrillOpensTheLatestBackupWithAnIdentityItWipes; }
    }
}
