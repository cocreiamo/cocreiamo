package StatusPagesWithoutARepositoryEach {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R46'> statusPagesWithoutARepositoryEach {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0017"; }
        doc /* The status page of a site shall be served at a name under
             * the site's own, by one service that checks every site;
             * no site shall need a repository of its own for it, and
             * the credential that deploys that service shall reach its
             * repository alone. */
        subject sys : System;
    }

    satisfy statusPagesWithoutARepositoryEach by infrastructure;

    verification def test_R46_status_pages_without_a_repository_each {
        subject sys : System;
        objective { verify statusPagesWithoutARepositoryEach; }
    }
}
