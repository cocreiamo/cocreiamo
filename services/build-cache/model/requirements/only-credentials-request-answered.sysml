package OnlyCredentialsRequestAnswered {
    private import BuildCache::*;
    private import Traceability::*;

    requirement onlyCredentialsRequestAnswered {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* Besides the paths of the cache, only the request for
             * credentials shall be answered: any other path as not found,
             * any other method as not allowed, naming the method that is. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject issuer : Issuer;
    }

    satisfy onlyCredentialsRequestAnswered by buildCache.issuer;

    verification def test_only_credentials_request_answered {
        subject issuer : Issuer;
        objective { verify onlyCredentialsRequestAnswered; }
    }
}
