package HookRefusesSleepLoops {
    private import Shared::*;
    private import Traceability::*;

    requirement hookRefusesSleepLoops {
        doc /* The hook that guards waiting shall refuse a for, while or
             * until loop whose body calls sleep, and allow a sleep
             * outside a loop. A wait is on an event; a loop that
             * polls waits by hope. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-hooks-guard-the-agents-commands"; }
        @Characteristics { type = RequirementType::functional; rationale = "A wait is on an event; a loop that polls waits by hope."; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy hookRefusesSleepLoops by toolchain;

    verification def test_hook_refuses_sleep_loops {
        subject tools : Toolchain;
        objective { verify hookRefusesSleepLoops; }
    }
}
