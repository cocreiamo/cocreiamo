package PageShowsIncidents {
    private import Status::*;
    private import Traceability::*;

    requirement pageShowsIncidents {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The page shall list the recent times an address was down, with
             * when, for how long or that it still is, and why, and every text
             * that comes from a configuration shall be shown as text and never
             * as markup. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject monitor : Monitor;
    }

    satisfy pageShowsIncidents by status.monitor;

    verification def test_page_shows_incidents {
        subject monitor : Monitor;
        objective { verify pageShowsIncidents; }
    }
}
