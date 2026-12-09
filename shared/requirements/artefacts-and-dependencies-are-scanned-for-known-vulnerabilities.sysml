package ArtefactsAndDependenciesAreScannedForKnownVulnerabilities {
    private import Shared::*;
    private import Traceability::*;

    requirement artefactsAndDependenciesAreScannedForKnownVulnerabilities {
        doc /* A scan for known vulnerabilities shall read every image, lock file and declared
             * dependency of the monorepo before the merge and on a schedule. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices"; }
        @Characteristics { type = RequirementType::quality; rationale = "A known vulnerability is found before it ships and after it is disclosed."; }
        frame SecretsAndPipelinesCannotBeTaken::secretsAndPipelinesCannotBeTaken;
        subject tools : Toolchain;
    }

    satisfy artefactsAndDependenciesAreScannedForKnownVulnerabilities by toolchain;

    verification def test_artefacts_and_dependencies_are_scanned_for_known_vulnerabilities {
        subject tools : Toolchain;
        objective { verify artefactsAndDependenciesAreScannedForKnownVulnerabilities; }
    }
}
