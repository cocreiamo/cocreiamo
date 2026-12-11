package TheRestoreDrillReadsOneSecretThroughFederationFromMainAlone {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement theRestoreDrillReadsOneSecretThroughFederationFromMainAlone {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-backup-recovery-point-and-time-are-24-hours"; }
        doc /* The identity of the weekly restore drill shall be a service account of its own with no key,
             * reached by federation only from the Environment of the drill on the main branch, holding the
             * role that reads the versions of the secret of the age identity on that secret alone and no
             * role on the project or the organization. */
        subject federation : IdentityFederation;
    }

    satisfy theRestoreDrillReadsOneSecretThroughFederationFromMainAlone by infrastructure.identityFederation;

    verification def test_the_restore_drill_reads_one_secret_through_federation_from_main_alone {
        subject sys : System;
        objective { verify theRestoreDrillReadsOneSecretThroughFederationFromMainAlone; }
    }

    verification def test_the_restore_drill_reads_one_secret_through_federation_from_main_alone_detects_violation {
        subject sys : System;
        objective { verify theRestoreDrillReadsOneSecretThroughFederationFromMainAlone; }
    }
}
