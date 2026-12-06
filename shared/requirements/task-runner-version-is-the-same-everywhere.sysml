package TaskRunnerVersionIsTheSameEverywhere {
    private import Shared::*;
    private import Traceability::*;

    requirement taskRunnerVersionIsTheSameEverywhere {
        doc /* Every workflow and the development container shall set up the same exact
             * version of the task runner. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-recover-generic-pieces-and-adopt-mature-ci-practices"; }
        @Characteristics { type = RequirementType::quality; rationale = "A person and the CI run the same tasks the same way."; }
        frame TheChecksGiveTheSameResultOnEveryMachine::theChecksGiveTheSameResultOnEveryMachine;
        subject tools : Toolchain;
    }

    satisfy taskRunnerVersionIsTheSameEverywhere by toolchain;

    verification def test_task_runner_version_is_the_same_everywhere {
        subject tools : Toolchain;
        objective { verify taskRunnerVersionIsTheSameEverywhere; }
    }
}
