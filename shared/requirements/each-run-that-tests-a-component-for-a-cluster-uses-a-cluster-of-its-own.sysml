package EachRunThatTestsAComponentForAClusterUsesAClusterOfItsOwn {
    private import Shared::*;
    private import Traceability::*;

    requirement eachRunThatTestsAComponentForAClusterUsesAClusterOfItsOwn {
        doc /* Each run that tests a component destined for a cluster shall test it in a cluster created for that run alone and removed when the run ends. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-cozystack-is-the-target-and-comes-later"; }
        @Characteristics { type = RequirementType::quality; rationale = "Operators, charts and admission rules are tested as production runs them and leave nothing behind."; status = RequirementStatus::proposed; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy eachRunThatTestsAComponentForAClusterUsesAClusterOfItsOwn by toolchain;

    verification def test_each_run_that_tests_a_component_for_a_cluster_uses_a_cluster_of_its_own {
        subject tools : Toolchain;
        objective { verify eachRunThatTestsAComponentForAClusterUsesAClusterOfItsOwn; }
    }
}
