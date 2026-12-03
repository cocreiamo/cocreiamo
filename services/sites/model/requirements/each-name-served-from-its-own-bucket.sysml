package EachNameServedFromItsOwnBucket {
    private import Sites::*;
    private import Traceability::*;

    requirement eachNameServedFromItsOwnBucket {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* Each name shall be served from the store of its own site
             * and from no other, and a name that belongs to no site
             * shall be answered as not found. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject server : Server;
    }

    satisfy eachNameServedFromItsOwnBucket by sites.server;

    verification def test_each_name_served_from_its_own_bucket {
        subject server : Server;
        objective { verify eachNameServedFromItsOwnBucket; }
    }
}
