package ASecretFindingNeverPrintsItsValue {
    private import Shared::*;
    private import Traceability::*;

    requirement aSecretFindingNeverPrintsItsValue {
        doc /* A secret scan shall redact the value of every finding. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-identity-secrets-and-certificates"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A finding that prints its value copies the secret into a public log."; }
        frame SecretsAndPipelinesCannotBeTaken::secretsAndPipelinesCannotBeTaken;
        subject tools : Toolchain;
    }

    satisfy aSecretFindingNeverPrintsItsValue by toolchain;

    verification def test_a_secret_finding_never_prints_its_value {
        subject tools : Toolchain;
        objective { verify aSecretFindingNeverPrintsItsValue; }
    }

    verification def test_a_secret_finding_never_prints_its_value_scan {
        subject tools : Toolchain;
        objective { verify aSecretFindingNeverPrintsItsValue; }
    }
}
