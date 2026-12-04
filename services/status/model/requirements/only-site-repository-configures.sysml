package OnlySiteRepositoryConfigures {
    private import Status::*;
    private import Traceability::*;

    requirement onlySiteRepositoryConfigures {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* A configuration, sent to one address for every site, shall be
             * stored for the one watched site the list gives to the repository of
             * the job, of the organization; a job of a repository the list
             * gives to no site, or to more than one, shall configure
             * nothing. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject monitor : Monitor;
    }

    satisfy onlySiteRepositoryConfigures by status.monitor;

    verification def test_only_site_repository_configures {
        subject monitor : Monitor;
        objective { verify onlySiteRepositoryConfigures; }
    }

    verification def test_only_site_repository_configures_for_any_claim {
        subject monitor : Monitor;
        objective { verify onlySiteRepositoryConfigures; }
    }

    verification def test_only_site_repository_configures_for_any_claim_detects_violation {
        subject monitor : Monitor;
        objective { verify onlySiteRepositoryConfigures; }
    }

    verification def test_a_repository_that_two_sites_name_configures_none {
        subject monitor : Monitor;
        objective { verify onlySiteRepositoryConfigures; }
    }
}
