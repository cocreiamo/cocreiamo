package TheStatusHistoryIsRestorable {
    private import Infrastructure::*;
    private import Traceability::*;
    private import ISQ::*;
    private import SI::*;

    requirement theStatusHistoryIsRestorable {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-status-pages-for-the-personal-site-and-the-client-sites"; }
        doc /* The history of the status pages shall be restorable to any
             * moment of the window that the platform's point-in-time restore
             * of the database gives, by a written procedure whose commands
             * name that database, and a restore drill of it shall be a
             * deadline of the register of deadlines. */
        subject repo : Repository;
        // What the restore keeps: the platform's own window on its free plan
        // (https://developers.cloudflare.com/d1/reference/time-travel/, read
        // 2026-12-09); it is 30 days on the paid plan. A loss noticed after the
        // window is not covered, and the procedure says so.
        attribute minRestoreWindowSeconds : ISQ::DurationValue = 604800 [SI::s];
    }

    satisfy theStatusHistoryIsRestorable by infrastructure.repository;

    verification def test_the_status_history_is_restorable {
        subject repo : Repository;
        objective { verify theStatusHistoryIsRestorable; }
    }

    verification def test_the_status_history_is_restorable_detects_violation {
        subject repo : Repository;
        objective { verify theStatusHistoryIsRestorable; }
    }
}
