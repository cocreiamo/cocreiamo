package SiteUpOnlyWithExpectedStatus {
    private import Status::*;
    private import Traceability::*;

    requirement siteUpOnlyWithExpectedStatus {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* An address shall be up only when it answers a request for it,
             * following redirects, within ten seconds, with the status its site
             * expects; a request shall name the monitor and nobody else, and an
             * address that does not answer shall be down with the reason. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject monitor : Monitor;
    }

    satisfy siteUpOnlyWithExpectedStatus by status.monitor;

    verification def test_site_up_only_with_expected_status {
        subject monitor : Monitor;
        objective { verify siteUpOnlyWithExpectedStatus; }
    }
}
