package TokenWithinItsValidity {
    private import BuildCache::*;
    private import Traceability::*;

    requirement tokenWithinItsValidity {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* A token shall be accepted only between its start and its
             * expiry, and a token that states no expiry shall be refused. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject issuer : Issuer;
    }

    satisfy tokenWithinItsValidity by buildCache.issuer;

    verification def test_token_within_its_validity {
        subject issuer : Issuer;
        objective { verify tokenWithinItsValidity; }
    }
}
