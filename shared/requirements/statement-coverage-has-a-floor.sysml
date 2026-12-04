package StatementCoverageHasAFloor {
    private import Shared::*;
    private import Traceability::*;

    requirement statementCoverageHasAFloor {
        doc /* The coverage task of every component that has automated tests shall fail when the share of its statements that those tests run falls below the floor that this requirement holds for the kind of component. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices"; }
        @Characteristics { type = RequirementType::quality; rationale = "A fix or a feature that no test runs is not protected against its own regression."; }
        subject tools : Toolchain;
        // Statements of the source of a Worker (src/), by istanbul under the Workers test pool, and the
        // three measured (sites 98.41, status 94.05, build-cache 100) rounded down to the lowest;
        // measured on 2026-12-04 on a developer machine of 16 vCPU and 14 GB.
        attribute minWorkerStatementCoveragePercent : ScalarValues::Integer = 94;
        // Statements of mise-tasks/ run in the process of the tests of shared/ (a tool that a test starts
        // as a command is not seen); the whole suite measured 78 percent (2915 statements, 633 missed)
        // on the same machine and day, in 481 s, which is why the task is not part of the 300 s check.
        attribute minToolStatementCoveragePercent : ScalarValues::Integer = 78;
    }

    satisfy statementCoverageHasAFloor by toolchain;

    verification def test_statement_coverage_has_a_floor {
        subject tools : Toolchain;
        objective { verify statementCoverageHasAFloor; }
    }

}
