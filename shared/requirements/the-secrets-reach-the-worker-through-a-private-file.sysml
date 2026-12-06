package TheSecretsReachTheWorkerThroughAPrivateFile {
    private import Shared::*;
    private import Traceability::*;

    requirement theSecretsReachTheWorkerThroughAPrivateFile {
        doc /* The deploy of a Worker shall hand the secrets to the Worker
             * through a file that only its user reads, outside the checkout
             * and removed at the end of the step. */
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-identity-secrets-and-certificates"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A secret in a shared file or an argument can be read by another process or a later step."; }
        frame SecretsAndPipelinesCannotBeTaken::secretsAndPipelinesCannotBeTaken;
        subject tools : Toolchain;
    }

    satisfy theSecretsReachTheWorkerThroughAPrivateFile by toolchain;

    verification def test_the_secrets_reach_the_worker_through_a_private_file {
        subject tools : Toolchain;
        objective { verify theSecretsReachTheWorkerThroughAPrivateFile; }
    }
}
