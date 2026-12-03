package TokenRequired {
    private import BuildCache::*;
    private import Traceability::*;

    requirement tokenRequired {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* A request that carries no token of a job, or carries anything
             * that is not one, shall be refused as unauthenticated. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject issuer : Issuer;
    }

    satisfy tokenRequired by buildCache.issuer;

    verification def test_token_required {
        subject issuer : Issuer;
        objective { verify tokenRequired; }
    }
}
