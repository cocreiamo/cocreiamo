package PublicEndpointsAreScannedDynamically {
    private import Shared::*;
    private import Traceability::*;

    requirement publicEndpointsAreScannedDynamically {
        doc /* A dynamic baseline scan shall read every public hostname of the Workers and sites on a schedule, take the hostnames of the Workers from their configuration, report without failing a deploy, and accept a finding only beside its reason. */
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-adopt-the-security-workflows-of-the-gap-report"; }
        @Characteristics { type = RequirementType::quality; rationale = "A weakness that shows only in a running response is found without waiting for a person to look."; }
        frame SecretsAndPipelinesCannotBeTaken::secretsAndPipelinesCannotBeTaken;
        subject tools : Toolchain;
    }

    satisfy publicEndpointsAreScannedDynamically by toolchain;

    verification def test_public_endpoints_are_scanned_dynamically {
        subject tools : Toolchain;
        objective { verify publicEndpointsAreScannedDynamically; }
    }
}
