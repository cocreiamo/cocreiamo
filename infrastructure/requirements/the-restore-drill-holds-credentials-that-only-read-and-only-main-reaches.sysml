package TheRestoreDrillHoldsCredentialsThatOnlyReadAndOnlyMainReaches {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement theRestoreDrillHoldsCredentialsThatOnlyReadAndOnlyMainReaches {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        doc /* The credential with which the restore drill reads the stored backups shall read the objects of the one bucket of the organization's backup and write none, and shall be a secret of an Environment that only the default branch enters. */
        subject pipe : Pipeline;
    }

    satisfy theRestoreDrillHoldsCredentialsThatOnlyReadAndOnlyMainReaches by infrastructure.pipeline;

    verification def test_the_restore_drill_holds_credentials_that_only_read_and_only_main_reaches {
        subject pipe : Pipeline;
        objective { verify theRestoreDrillHoldsCredentialsThatOnlyReadAndOnlyMainReaches; }
    }

    verification def test_the_restore_drill_token_reads_the_organizations_bucket_alone {
        subject pipe : Pipeline;
        objective { verify theRestoreDrillHoldsCredentialsThatOnlyReadAndOnlyMainReaches; }
    }
}
