package InvalidSiteRefused {
    private import Sites::*;
    private import Traceability::*;

    requirement invalidSiteRefused {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* A publication shall be refused before anything is written
             * when the name of its version is not valid or already in
             * use, when the site has no home page, or when a header it
             * declares is not a name and a value of one line. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject publisher : Publisher;
    }

    satisfy invalidSiteRefused by sites.publisher;

    verification def test_invalid_site_refused {
        subject publisher : Publisher;
        objective { verify invalidSiteRefused; }
    }
}
