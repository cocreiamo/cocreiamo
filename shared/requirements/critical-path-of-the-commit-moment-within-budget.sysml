package CriticalPathOfTheCommitMomentWithinBudget {
    private import Shared::*;
    private import Traceability::*;

    requirement criticalPathOfTheCommitMomentWithinBudget {
        doc /* The time from the start of a run of the check workflow on the
             * default branch to the end of its last job shall not exceed the
             * budget held by this requirement, taken as the median of the last
             * ten successful runs as the platform reports their jobs. The
             * check reads the platform, so it runs on a schedule. */
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-ci-and-checks-run-in-parallel-and-generated-files-are-not-committed"; }
        @Characteristics { type = RequirementType::quality; rationale = "A limit on one job does not bound a chain of jobs that wait for each other."; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        subject tools : Toolchain;
        // Includes the installation of the tools, the comparison with the
        // merge base and the longest chain of jobs; holds on a hosted
        // runner of a public repository (4 vCPU, 16 GB). Evidence: runs
        // 47339990375 and 47333203282 of 2026-12-04 took 284 s and 295 s
        // from start to the last job, as the platform reports.
        attribute maxCriticalPathSeconds : ISQ::DurationValue = 300 [SI::s];
    }

    satisfy criticalPathOfTheCommitMomentWithinBudget by toolchain;

    verification def test_critical_path_of_the_commit_moment_within_budget {
        subject tools : Toolchain;
        objective { verify criticalPathOfTheCommitMomentWithinBudget; }
    }
}
