package AnAgentSessionRunsOnlyTheTestsOfTheFilesItTouched {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentSessionRunsOnlyTheTestsOfTheFilesItTouched {
        doc /* The session hook shall refuse the whole test suite, the aggregate check tasks and every Bazel build or test run by an agent session on the workstation, and allow the tests related to changed files and the type check of one package, unless an owner lifts it with the break-glass of the session. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-hosted-first-verification"; }
        @Characteristics { type = RequirementType::functional; rationale = "Heavy local runs by several agents exhaust the memory of the shared workstation, and CI runs the full verification."; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        subject tools : Toolchain;
    }

    satisfy anAgentSessionRunsOnlyTheTestsOfTheFilesItTouched by toolchain;

    verification def test_an_agent_session_runs_only_the_tests_of_the_files_it_touched {
        subject tools : Toolchain;
        objective { verify anAgentSessionRunsOnlyTheTestsOfTheFilesItTouched; }
    }
}
