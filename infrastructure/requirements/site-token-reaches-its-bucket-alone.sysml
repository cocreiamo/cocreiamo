package SiteTokenReachesItsBucketAlone {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R43'> siteTokenReachesItsBucketAlone {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0020"; }
        doc /* The credential with which the repository of a site
             * publishes shall reach the storage of that site alone,
             * and shall reach that repository from the pipeline; two
             * sites shall never share their storage. */
        subject sys : System;
    }

    satisfy siteTokenReachesItsBucketAlone by infrastructure;

    verification def test_R43_site_token_reaches_its_bucket_alone {
        subject sys : System;
        objective { verify siteTokenReachesItsBucketAlone; }
    }
}
