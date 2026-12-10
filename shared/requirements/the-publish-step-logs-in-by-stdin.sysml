package ThePublishStepLogsInByStdin {
    private import Shared::*;
    private import Traceability::*;

    requirement thePublishStepLogsInByStdin {
        doc /* The publish step shall pass the registry token by standard input
             * and the images as arguments. */
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-identity-secrets-and-certificates"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A token passed as an argument appears in the process list and the logs."; }
        frame SecretsAndPipelinesCannotBeTaken::secretsAndPipelinesCannotBeTaken;
        subject tools : Toolchain;
    }

    satisfy thePublishStepLogsInByStdin by toolchain;

    verification def test_the_publish_step_logs_in_by_stdin {
        subject tools : Toolchain;
        objective { verify thePublishStepLogsInByStdin; }
    }
}
