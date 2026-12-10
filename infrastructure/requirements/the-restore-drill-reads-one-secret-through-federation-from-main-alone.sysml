package TheRestoreDrillReadsOneSecretThroughFederationFromMainAlone {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement theRestoreDrillReadsOneSecretThroughFederationFromMainAlone {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        doc /* The restore drill of the backups shall reach the key that decrypts them only by federation, as a service account of its own that holds the role that reads the versions of that one secret and no other role, and only from a job of its own Environment on the default branch; no key file of that service account shall exist. */
        subject federation : IdentityFederation;
    }

    satisfy theRestoreDrillReadsOneSecretThroughFederationFromMainAlone by infrastructure.identityFederation;

    verification def test_the_restore_drill_reads_one_secret_through_federation_from_main_alone {
        subject federation : IdentityFederation;
        objective { verify theRestoreDrillReadsOneSecretThroughFederationFromMainAlone; }
    }
}
