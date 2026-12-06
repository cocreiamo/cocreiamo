package CodeScanningRunsOnEveryChangeAndWeekly {
    private import Shared::*;
    private import Traceability::*;

    requirement codeScanningRunsOnEveryChangeAndWeekly {
        doc /* Code scanning shall analyse the code of the monorepo, third-party code
             * excluded, on every pull request, in the merge queue, on the default branch and
             * once a week. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices"; }
        @Characteristics { type = RequirementType::quality; rationale = "A finding in our code is seen before the merge, and a new rule finds old code within a week."; }
        frame SecretsAndPipelinesCannotBeTaken::secretsAndPipelinesCannotBeTaken;
        subject tools : Toolchain;
    }

    satisfy codeScanningRunsOnEveryChangeAndWeekly by toolchain;

    verification def test_code_scanning_runs_on_every_change_and_weekly {
        subject tools : Toolchain;
        objective { verify codeScanningRunsOnEveryChangeAndWeekly; }
    }
}
