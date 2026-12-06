package InfrastructureCodeIsScannedForMisconfiguration {
    private import Shared::*;
    private import Traceability::*;

    requirement infrastructureCodeIsScannedForMisconfiguration {
        doc /* The configuration scan shall read the infrastructure code and fail on a finding that no suppression, written beside its reason, accepts. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-adopt-the-security-workflows-of-the-gap-report"; }
        @Characteristics { type = RequirementType::quality; rationale = "A public bucket or an open firewall rule is refused before it is applied."; }
        frame SecretsAndPipelinesCannotBeTaken::secretsAndPipelinesCannotBeTaken;
        subject tools : Toolchain;
    }

    satisfy infrastructureCodeIsScannedForMisconfiguration by toolchain;

    verification def test_infrastructure_code_is_scanned_for_misconfiguration {
        subject tools : Toolchain;
        objective { verify infrastructureCodeIsScannedForMisconfiguration; }
    }
}
