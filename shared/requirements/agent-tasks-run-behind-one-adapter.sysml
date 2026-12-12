package AgentTasksRunBehindOneAdapter {
    private import Shared::*;
    private import Traceability::*;

    requirement agentTasksRunBehindOneAdapter {
        doc /* Every task an agent runs, locally or in CI, shall be a versioned file of the shared
             * folder run by one entry point, through one adapter of an agent command-line tool,
             * with read-only access unless the task declares otherwise. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-11-mutation-testing-renovate-and-the-agent-port"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "The agent tool can be replaced without touching a task or a workflow."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy agentTasksRunBehindOneAdapter by toolchain;


    verification def test_agent_tasks_run_behind_one_adapter {
        subject tools : Toolchain;
        objective { verify agentTasksRunBehindOneAdapter; }
    }
}
