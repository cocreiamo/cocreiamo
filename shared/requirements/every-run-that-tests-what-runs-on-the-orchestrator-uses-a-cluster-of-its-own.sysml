package EveryRunThatTestsWhatRunsOnTheOrchestratorUsesAClusterOfItsOwn {
    private import Shared::*;
    private import Traceability::*;

    requirement everyRunThatTestsWhatRunsOnTheOrchestratorUsesAClusterOfItsOwn {
        doc /* Each run that tests what will run on the container orchestrator shall create a cluster of its own inside the runner and remove it at the end of the run. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-cozystack-is-the-target-and-comes-later"; }
        @Characteristics { type = RequirementType::quality; rationale = "Operators, charts and admission rules are tested as production runs them and leave nothing behind."; status = RequirementStatus::proposed; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy everyRunThatTestsWhatRunsOnTheOrchestratorUsesAClusterOfItsOwn by toolchain;

    verification def test_every_run_that_tests_what_runs_on_the_orchestrator_uses_a_cluster_of_its_own {
        subject tools : Toolchain;
        objective { verify everyRunThatTestsWhatRunsOnTheOrchestratorUsesAClusterOfItsOwn; }
    }
}
