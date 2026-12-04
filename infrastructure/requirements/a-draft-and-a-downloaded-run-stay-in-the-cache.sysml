package ADraftAndADownloadedRunStayInTheCache {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement aDraftAndADownloadedRunStayInTheCache {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell"; }
        doc /* The tasks that draft a resource and that download a run shall
             * write under the cache only, and refuse a kind or a run that is
             * not valid. */
        subject repo : Repository;
    }

    satisfy aDraftAndADownloadedRunStayInTheCache by infrastructure.repository;

    verification def test_a_draft_and_a_downloaded_run_stay_in_the_cache {
        subject repo : Repository;
        objective { verify aDraftAndADownloadedRunStayInTheCache; }
    }

    verification def test_a_draft_and_a_downloaded_run_stay_in_the_cache_kind {
        subject repo : Repository;
        objective { verify aDraftAndADownloadedRunStayInTheCache; }
    }

    verification def test_a_draft_and_a_downloaded_run_stay_in_the_cache_run_id {
        subject repo : Repository;
        objective { verify aDraftAndADownloadedRunStayInTheCache; }
    }

    verification def test_a_draft_and_a_downloaded_run_stay_in_the_cache_run {
        subject repo : Repository;
        objective { verify aDraftAndADownloadedRunStayInTheCache; }
    }
}
