package ThePageSaysWhenTheChecksHaveStopped {
    private import Status::*;
    private import Traceability::*;
    private import ISQ::*;
    private import SI::*;

    requirement thePageSaysWhenTheChecksHaveStopped {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* When the last run of the schedule is older than the threshold,
             * or there is none, the page and the data of a site shall say that
             * the checks have stopped and shall show no address as up or down,
             * with the time of the last run; a run exactly at the threshold
             * shall still count as fresh. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject monitor : Monitor;
        // The age of the last row of the runs table at the moment a page is
        // read. It is three intervals of the schedule (five minutes each):
        // one late start of a run by the platform, which runs scheduled
        // Workers on spare machines with no guarantee of the second, and one
        // more. Longer would let a stopped schedule show "up" for more than a
        // quarter of an hour. The heartbeat of infrastructure/monitoring
        // is bound to the same figure (requirement
        // aStoppedStatusScheduleIsNoticedWithinTheThreshold).
        attribute maxCheckAgeSeconds : ISQ::DurationValue = 900 [SI::s];
    }

    satisfy thePageSaysWhenTheChecksHaveStopped by status.monitor;

    verification def test_the_page_says_when_the_checks_have_stopped {
        subject monitor : Monitor;
        objective { verify thePageSaysWhenTheChecksHaveStopped; }
    }

    verification def test_the_page_says_when_the_checks_have_stopped_without_any_run {
        subject monitor : Monitor;
        objective { verify thePageSaysWhenTheChecksHaveStopped; }
    }

    verification def test_the_page_says_when_the_checks_have_stopped_detects_violation {
        subject monitor : Monitor;
        objective { verify thePageSaysWhenTheChecksHaveStopped; }
    }
}
