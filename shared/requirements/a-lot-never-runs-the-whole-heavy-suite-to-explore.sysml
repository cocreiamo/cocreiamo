package ALotNeverRunsTheWholeHeavySuiteToExplore {
    private import Shared::*;
    private import Traceability::*;

    requirement aLotNeverRunsTheWholeHeavySuiteToExplore {
        doc /* A lot whose base is the default branch shall verify with the light checks and the tests it touches, never running the whole heavy suite to explore. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-hosted-first-verification"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A whole heavy run for exploration spends the budget of the hosted jobs."; status = RequirementStatus::proposed; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        subject tools : Toolchain;
    }

    satisfy aLotNeverRunsTheWholeHeavySuiteToExplore by toolchain;

    verification def test_a_lot_never_runs_the_whole_heavy_suite_to_explore {
        subject tools : Toolchain;
        objective { verify aLotNeverRunsTheWholeHeavySuiteToExplore; }
    }
}
