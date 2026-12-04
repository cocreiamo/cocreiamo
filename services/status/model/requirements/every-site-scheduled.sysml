package EverySiteScheduled {
    private import Status::*;
    private import Traceability::*;

    requirement everySiteScheduled {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* Every five minutes, every address of every site the platform's
             * list marks as watched shall be put to be checked, as the last
             * publication of the site configured it or, when it configured
             * nothing, its home page expecting success; the list is the
             * platform's, written by its pipeline, read whole at each run, and
             * the time of the run shall be kept. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject monitor : Monitor;
    }

    satisfy everySiteScheduled by status.monitor;

    verification def test_every_site_scheduled {
        subject monitor : Monitor;
        objective { verify everySiteScheduled; }
    }

    verification def test_the_list_is_read_page_after_page_until_it_is_complete {
        subject monitor : Monitor;
        objective { verify everySiteScheduled; }
    }
}
