package TheSkippedTestsDoNotGrow {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement theSkippedTestsDoNotGrow {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell"; }
        doc /* The count of skipped tests shall not grow past the tests that
             * wait for the pipeline to be rebound. */
        subject repo : Repository;
    }

    satisfy theSkippedTestsDoNotGrow by infrastructure.repository;

    verification def test_the_skipped_tests_do_not_grow {
        subject repo : Repository;
        objective { verify theSkippedTestsDoNotGrow; }
    }
}
