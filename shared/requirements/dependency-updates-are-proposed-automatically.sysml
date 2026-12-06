package DependencyUpdatesAreProposedAutomatically {
    private import Shared::*;
    private import Traceability::*;

    requirement dependencyUpdatesAreProposedAutomatically {
        doc /* Every pinned tool, action, image and package shall be proposed for update by an
             * automated pull request when a newer version exists. */
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices"; }
        @Characteristics { type = RequirementType::quality; rationale = "Pins stay exact without going stale."; }
        frame SecretsAndPipelinesCannotBeTaken::secretsAndPipelinesCannotBeTaken;
        subject tools : Toolchain;
    }

    satisfy dependencyUpdatesAreProposedAutomatically by toolchain;

    verification def test_dependency_updates_are_proposed_automatically {
        subject tools : Toolchain;
        objective { verify dependencyUpdatesAreProposedAutomatically; }
    }
}
