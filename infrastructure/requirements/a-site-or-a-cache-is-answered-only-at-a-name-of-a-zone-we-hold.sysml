package ASiteOrACacheIsAnsweredOnlyAtANameOfAZoneWeHold {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement aSiteOrACacheIsAnsweredOnlyAtANameOfAZoneWeHold {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0015"; }
        @Source { kind = SourceKind::adr; adr = "0017"; }
        doc /* A site, the store of a build cache and a status page shall be
             * answered only at a name of a zone the platform holds; a name outside
             * those zones shall be refused. */
        subject sys : System;
    }

    satisfy aSiteOrACacheIsAnsweredOnlyAtANameOfAZoneWeHold by infrastructure;

    verification def test_a_site_or_a_cache_is_answered_only_at_a_name_of_a_zone_we_hold {
        subject sys : System;
        objective { verify aSiteOrACacheIsAnsweredOnlyAtANameOfAZoneWeHold; }
    }
}
