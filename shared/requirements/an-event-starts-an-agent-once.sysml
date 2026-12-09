package AnEventStartsAnAgentOnce {
    private import Shared::*;
    private import Traceability::*;

    requirement anEventStartsAnAgentOnce {
        doc /* The dispatcher shall start an agent once for an event and never
             * retry an agent that failed to start. */
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        frame CollidingWork::collidingWork;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-agents-are-bounded-by-few-fixed-boundaries-not-least-privilege"; }
        @Characteristics { type = RequirementType::functional; rationale = "An event that starts agents again and again spends the budget and repeats the action."; }
        subject tools : Toolchain;
    }

    satisfy anEventStartsAnAgentOnce by toolchain;

    verification def test_an_event_starts_an_agent_once {
        subject tools : Toolchain;
        objective { verify anEventStartsAnAgentOnce; }
    }

    verification def test_an_event_starts_an_agent_once_failed_start_not_retried {
        subject tools : Toolchain;
        objective { verify anEventStartsAnAgentOnce; }
    }
}
