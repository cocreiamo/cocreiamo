package EveryRunnerImageIsNamedByVersion {
    private import Shared::*;
    private import Traceability::*;

    requirement everyRunnerImageIsNamedByVersion {
        doc /* Every job that runs on a hosted runner shall name the runner
             * image by an exact version. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-workflow-security-checks"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A moving runner image changes what a job runs on without a change of the repository."; }
        frame TheChecksGiveTheSameResultOnEveryMachine::theChecksGiveTheSameResultOnEveryMachine;
        subject tools : Toolchain;
    }

    satisfy everyRunnerImageIsNamedByVersion by toolchain;

    verification def test_every_runner_image_is_named_by_version {
        subject tools : Toolchain;
        objective { verify everyRunnerImageIsNamedByVersion; }
    }
}
