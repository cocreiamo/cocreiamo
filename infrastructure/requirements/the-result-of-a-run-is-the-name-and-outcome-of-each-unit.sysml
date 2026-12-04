package TheResultOfARunIsTheNameAndOutcomeOfEachUnit {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement theResultOfARunIsTheNameAndOutcomeOfEachUnit {
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell"; }
        doc /* The result task shall print the name and the outcome of each
             * unit and nothing else, and say so when a run has no report. */
        subject repo : Repository;
    }

    satisfy theResultOfARunIsTheNameAndOutcomeOfEachUnit by infrastructure.repository;

    verification def test_the_result_of_a_run_is_the_name_and_outcome_of_each_unit {
        subject repo : Repository;
        objective { verify theResultOfARunIsTheNameAndOutcomeOfEachUnit; }
    }

    verification def test_the_result_of_a_run_is_the_name_and_outcome_of_each_unit_no_report {
        subject repo : Repository;
        objective { verify theResultOfARunIsTheNameAndOutcomeOfEachUnit; }
    }
}
