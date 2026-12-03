package TokenNeverLogged {
    private import BuildCache::*;
    private import Traceability::*;

    requirement tokenNeverLogged {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* No token, and no part of one, shall be written to a log or
             * returned in a response. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject issuer : Issuer;
    }

    satisfy tokenNeverLogged by buildCache.issuer;

    verification def test_token_never_logged {
        subject issuer : Issuer;
        objective { verify tokenNeverLogged; }
    }
}
