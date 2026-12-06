package AgentAdapterOnlyTranslates {
    private import Shared::*;
    private import Traceability::*;

    requirement agentAdapterOnlyTranslates {
        doc /* The adapter of the agent tool's command hook shall take
             * only the command from the tool's input, give it to every
             * hook that reads a command, refuse when one refuses or
             * fails, refuse an input that is not the object the tool
             * sends, let through an object that holds no command, and
             * decide nothing itself. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-30-every-tool-is-an-adapter-of-a-neutral-source"; }
        @Characteristics { type = RequirementType::'interface'; rationale = "The tool adapter must add no rule, so the neutral hooks stay the one source."; }
        frame FounderCanLeaveEveryProvider::founderCanLeaveEveryProvider;
        subject tools : Toolchain;
    }

    satisfy agentAdapterOnlyTranslates by toolchain;

    verification def test_agent_adapter_only_translates {
        subject tools : Toolchain;
        objective { verify agentAdapterOnlyTranslates; }
    }
}
