package OnlyListedRepositoryWrites {
    private import BuildCache::*;
    private import Traceability::*;

    requirement onlyListedRepositoryWrites {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* Credentials shall be given only to a job of a repository on
             * the list of writers, matched by the identifier of the
             * repository, the identifier of its owner and its name, all
             * three. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject issuer : Issuer;
    }

    satisfy onlyListedRepositoryWrites by buildCache.issuer;

    verification def test_only_listed_repository_writes {
        subject issuer : Issuer;
        objective { verify onlyListedRepositoryWrites; }
    }
}
