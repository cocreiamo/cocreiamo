package TheBootstrapRunsOnlyWhatItIsAskedFor {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement theBootstrapRunsOnlyWhatItIsAskedFor {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell"; }
        doc /* The bootstrap task shall run nothing without an argument, plan
             * into a file that its apply uses and print no token. */
        subject repo : Repository;
    }

    satisfy theBootstrapRunsOnlyWhatItIsAskedFor by infrastructure.repository;

    verification def test_the_bootstrap_runs_only_what_it_is_asked_for {
        subject repo : Repository;
        objective { verify theBootstrapRunsOnlyWhatItIsAskedFor; }
    }

    verification def test_the_bootstrap_runs_only_what_it_is_asked_for_plan_file {
        subject repo : Repository;
        objective { verify theBootstrapRunsOnlyWhatItIsAskedFor; }
    }

    verification def test_the_bootstrap_runs_only_what_it_is_asked_for_local_state {
        subject repo : Repository;
        objective { verify theBootstrapRunsOnlyWhatItIsAskedFor; }
    }

    verification def test_the_bootstrap_runs_only_what_it_is_asked_for_argument {
        subject repo : Repository;
        objective { verify theBootstrapRunsOnlyWhatItIsAskedFor; }
    }
}
