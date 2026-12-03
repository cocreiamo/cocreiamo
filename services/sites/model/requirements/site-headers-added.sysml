package SiteHeadersAdded {
    private import Sites::*;
    private import Traceability::*;

    requirement siteHeadersAdded {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The headers a site declares for a version shall be added
             * to the responses of that version. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject server : Server;
    }

    satisfy siteHeadersAdded by sites.server;

    verification def test_site_headers_added {
        subject server : Server;
        objective { verify siteHeadersAdded; }
    }
}
