package EveryScriptStartsTheInterpreterIsolated {
    private import Shared::*;
    private import Traceability::*;

    requirement everyScriptStartsTheInterpreterIsolated {
        doc /* Every Python interpreter that a workflow or a task starts shall
             * run in isolated mode. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-04-tests-for-every-gap-and-tools-over-home-grown-shell"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An interpreter that reads the current directory can run a planted module."; }
        frame SecretsAndPipelinesCannotBeTaken::secretsAndPipelinesCannotBeTaken;
        subject tools : Toolchain;
    }

    satisfy everyScriptStartsTheInterpreterIsolated by toolchain;

    verification def test_every_script_starts_the_interpreter_isolated {
        subject tools : Toolchain;
        objective { verify everyScriptStartsTheInterpreterIsolated; }
    }
}
