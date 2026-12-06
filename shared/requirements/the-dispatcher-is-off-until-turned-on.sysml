package TheDispatcherIsOffUntilTurnedOn {
    private import Shared::*;
    private import Traceability::*;

    requirement theDispatcherIsOffUntilTurnedOn {
        doc /* The dispatcher shall start nothing unless the founder turned it
             * on. */
        frame UnstoppableAgent::unstoppableAgent;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-agents-are-bounded-by-few-fixed-boundaries-not-least-privilege"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The founder alone decides whether agents start on their machine."; priority = Priority::essential; stability = Stability::stable; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy theDispatcherIsOffUntilTurnedOn by toolchain;

    verification def test_the_dispatcher_is_off_until_turned_on {
        subject tools : Toolchain;
        objective { verify theDispatcherIsOffUntilTurnedOn; }
    }

    verification def test_the_dispatcher_is_off_until_turned_on_nothing_starts {
        subject tools : Toolchain;
        objective { verify theDispatcherIsOffUntilTurnedOn; }
    }

    verification def test_the_dispatcher_is_off_until_turned_on_command_line {
        subject tools : Toolchain;
        objective { verify theDispatcherIsOffUntilTurnedOn; }
    }

    verification def test_the_dispatcher_is_off_until_turned_on_wrong_usage {
        subject tools : Toolchain;
        objective { verify theDispatcherIsOffUntilTurnedOn; }
    }
}
