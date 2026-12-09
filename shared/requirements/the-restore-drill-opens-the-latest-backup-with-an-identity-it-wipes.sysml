package TheRestoreDrillOpensTheLatestBackupWithAnIdentityItWipes {
    private import Shared::*;
    private import Traceability::*;

    requirement theRestoreDrillOpensTheLatestBackupWithAnIdentityItWipes {
        doc /* The weekly restore drill shall open the latest stored backup with the age identity that it fetches with the short-lived token of a federated job, keeping that identity in a private directory of the runner's temp, never printing it nor putting it on a command line, and removing it when the step ends whether the check passes or fails; a missing or empty identity stops the drill before the check. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A backup nobody has opened with its key is not known to be restorable, and a key left on the runner or in a log is no longer the founder's alone."; }
        frame StolenCredential::stolenCredential;
        subject tools : Toolchain;
    }

    satisfy theRestoreDrillOpensTheLatestBackupWithAnIdentityItWipes by toolchain;

    verification def test_the_restore_drill_opens_the_backup_with_an_identity_that_is_wiped {
        subject tools : Toolchain;
        objective { verify theRestoreDrillOpensTheLatestBackupWithAnIdentityItWipes; }
    }

    verification def test_a_failed_check_still_wipes_the_identity {
        subject tools : Toolchain;
        objective { verify theRestoreDrillOpensTheLatestBackupWithAnIdentityItWipes; }
    }

    verification def test_a_refused_secret_stops_the_drill_before_the_check {
        subject tools : Toolchain;
        objective { verify theRestoreDrillOpensTheLatestBackupWithAnIdentityItWipes; }
    }

    verification def test_an_empty_secret_stops_the_drill_before_the_check {
        subject tools : Toolchain;
        objective { verify theRestoreDrillOpensTheLatestBackupWithAnIdentityItWipes; }
    }

    verification def test_a_missing_access_token_stops_the_drill {
        subject tools : Toolchain;
        objective { verify theRestoreDrillOpensTheLatestBackupWithAnIdentityItWipes; }
    }

    verification def test_the_restore_drill_workflow_reaches_google_cloud_by_federation_from_main_alone {
        subject tools : Toolchain;
        objective { verify theRestoreDrillOpensTheLatestBackupWithAnIdentityItWipes; }
    }
}
