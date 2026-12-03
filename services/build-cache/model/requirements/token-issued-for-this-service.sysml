package TokenIssuedForThisService {
    private import BuildCache::*;
    private import Traceability::*;

    requirement tokenIssuedForThisService {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* A token shall be accepted only when the hosting platform is
             * its issuer and this service is the audience it was asked
             * for. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject issuer : Issuer;
    }

    satisfy tokenIssuedForThisService by buildCache.issuer;

    verification def test_token_issued_for_this_service {
        subject issuer : Issuer;
        objective { verify tokenIssuedForThisService; }
    }
}
