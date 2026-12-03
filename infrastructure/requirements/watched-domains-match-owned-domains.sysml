package WatchedDomainsMatchOwnedDomains {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R38'> watchedDomainsMatchOwnedDomains {
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::adr; adr = "0020"; }
        doc /* The domains whose expiry is watched shall be exactly the
             * domains the repository declares as owned. */
        subject repo : Repository;
    }

    satisfy watchedDomainsMatchOwnedDomains by infrastructure.repository;

    verification def test_R38_watched_domains_match_owned_domains {
        subject sys : System;
        objective { verify watchedDomainsMatchOwnedDomains; }
    }
}
