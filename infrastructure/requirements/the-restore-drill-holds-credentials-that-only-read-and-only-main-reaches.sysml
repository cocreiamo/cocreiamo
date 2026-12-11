package TheRestoreDrillHoldsCredentialsThatOnlyReadAndOnlyMainReaches {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement theRestoreDrillHoldsCredentialsThatOnlyReadAndOnlyMainReaches {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-09-backup-recovery-point-and-time-are-24-hours"; }
        doc /* The weekly restore drill shall download the backup of the organization with a token of its own
             * that reads the objects of that one bucket and writes none, held in an Environment that only the
             * main branch enters. */
        subject sys : System;
    }

    satisfy theRestoreDrillHoldsCredentialsThatOnlyReadAndOnlyMainReaches by infrastructure;

    verification def test_the_restore_drill_holds_credentials_that_only_read_and_only_main_reaches {
        subject sys : System;
        objective { verify theRestoreDrillHoldsCredentialsThatOnlyReadAndOnlyMainReaches; }
    }

    verification def test_the_restore_drill_holds_credentials_that_only_read_and_only_main_reaches_detects_violation {
        subject sys : System;
        objective { verify theRestoreDrillHoldsCredentialsThatOnlyReadAndOnlyMainReaches; }
    }
}
