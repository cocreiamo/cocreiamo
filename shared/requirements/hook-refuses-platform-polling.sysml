package HookRefusesPlatformPolling {
    private import Shared::*;
    private import Traceability::*;

    requirement hookRefusesPlatformPolling {
        doc /* The hook that guards waiting for the hosting platform
             * shall refuse a loop, or the watch program, that reads a
             * run, a pull request or the platform's API, and the
             * platform's own watch commands whatever their interval;
             * it allows a single read, and a read after a loop has
             * ended. A program in another language that polls is for
             * the reviewer. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-hooks-guard-the-agents-commands"; }
        @Characteristics { type = RequirementType::functional; rationale = "A wait is on an event; polling the platform wastes calls and time."; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy hookRefusesPlatformPolling by toolchain;

    verification def test_hook_refuses_platform_polling {
        subject tools : Toolchain;
        objective { verify hookRefusesPlatformPolling; }
    }
}
