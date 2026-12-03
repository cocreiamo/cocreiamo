package BuildCacheWrittenOnlyWithShortCredentials {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R44'> buildCacheWrittenOnlyWithShortCredentials {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0015"; }
        doc /* What the builds of a product share shall be readable by
             * anyone and written only with credentials that last
             * minutes, derived from one credential that reaches that
             * store alone and is held outside the product's
             * repository; what a build stored shall be removed by age,
             * and a mirrored download never. */
        subject sys : System;
    }

    satisfy buildCacheWrittenOnlyWithShortCredentials by infrastructure;

    verification def test_R44_build_cache_written_only_with_short_credentials {
        subject sys : System;
        objective { verify buildCacheWrittenOnlyWithShortCredentials; }
    }
}
