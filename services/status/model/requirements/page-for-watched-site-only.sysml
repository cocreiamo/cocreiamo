package PageForWatchedSiteOnly {
    private import Status::*;
    private import Traceability::*;

    requirement pageForWatchedSiteOnly {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The status page of a site shall be answered only at the name
             * status followed by the name of a watched site of the list, with its
             * overall state, the state of each address and since when, the time
             * of the last check and the uptime of each of the last ninety days;
             * anything else shall be not found. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject monitor : Monitor;
    }

    satisfy pageForWatchedSiteOnly by status.monitor;

    verification def test_page_for_watched_site_only {
        subject monitor : Monitor;
        objective { verify pageForWatchedSiteOnly; }
    }
}
