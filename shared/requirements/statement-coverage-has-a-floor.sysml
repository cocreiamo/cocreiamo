package StatementCoverageHasAFloor {
    private import Shared::*;
    private import Traceability::*;

    requirement statementCoverageHasAFloor {
        doc /* The coverage task of every component that has automated tests shall fail when the share of its statements that those tests run falls below the floor that this requirement holds for that component. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-patch-times-coverage-floors-and-central-audit-logs"; }
        @Characteristics { type = RequirementType::quality; rationale = "A fix or a feature that no test runs is not protected against its own regression."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
        // Statements of the source of each Worker (src/), by istanbul under the Workers test pool; each floor is
        // the measure of 2026-12-04 rounded down (sites 98.41, status 94.05, build-cache 100), on a developer
        // machine of 16 vCPU and 14 GB.
        attribute sitesWorkerStatementCoveragePercent : ScalarValues::Integer = 98;
        attribute statusWorkerStatementCoveragePercent : ScalarValues::Integer = 95;
        attribute buildCacheWorkerStatementCoveragePercent : ScalarValues::Integer = 100;
        // Statements of mise-tasks/ of each folder, run in the process of its tests (a tool that a test
        // starts as a command is not seen), rounded down as the ratchet job read them: shared 79.19 on
        // 2026-12-05 (78.66 on a workstation the same day, which skips tests the hosted job runs; its task
        // takes about 480 s and is not part of the 300 s check); infrastructure and architecture likewise.
        attribute sharedToolsStatementCoveragePercent : ScalarValues::Integer = 79;
        attribute infrastructureToolsStatementCoveragePercent : ScalarValues::Integer = 84;
        attribute architectureToolsStatementCoveragePercent : ScalarValues::Integer = 90;
    }

    satisfy statementCoverageHasAFloor by toolchain;

    verification def test_statement_coverage_has_a_floor {
        subject tools : Toolchain;
        objective { verify statementCoverageHasAFloor; }
    }

}
