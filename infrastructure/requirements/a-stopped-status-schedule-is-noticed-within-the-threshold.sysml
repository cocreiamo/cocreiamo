package AStoppedStatusScheduleIsNoticedWithinTheThreshold {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement aStoppedStatusScheduleIsNoticedWithinTheThreshold {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-status-pages-for-the-personal-site-and-the-client-sites"; }
        doc /* The monitoring unit shall declare a heartbeat for the schedule
             * of the status Worker, expecting a call at each run, that tells
             * the maintainer within the time after which the status page says
             * its checks have stopped (900 seconds, the threshold of
             * requirement thePageSaysWhenTheChecksHaveStopped of the status
             * service), and shall refuse a grace that makes it later. */
        subject repo : Repository;
    }

    satisfy aStoppedStatusScheduleIsNoticedWithinTheThreshold by infrastructure.repository;

    verification def test_a_stopped_status_schedule_is_noticed_within_the_threshold {
        subject repo : Repository;
        objective { verify aStoppedStatusScheduleIsNoticedWithinTheThreshold; }
    }

    verification def test_a_stopped_status_schedule_is_noticed_within_the_threshold_detects_violation {
        subject repo : Repository;
        objective { verify aStoppedStatusScheduleIsNoticedWithinTheThreshold; }
    }
}
