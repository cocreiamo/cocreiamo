package TokenSignedByHostingPlatform {
    private import BuildCache::*;
    private import Traceability::*;

    requirement tokenSignedByHostingPlatform {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* A token shall be accepted only when the hosting platform
             * signed it, with the one algorithm that platform uses: a
             * token signed by anyone else, with a shared secret, or not
             * signed, shall be refused as unauthenticated. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject issuer : Issuer;
    }

    satisfy tokenSignedByHostingPlatform by buildCache.issuer;

    verification def test_token_signed_by_hosting_platform {
        subject issuer : Issuer;
        objective { verify tokenSignedByHostingPlatform; }
    }
}
