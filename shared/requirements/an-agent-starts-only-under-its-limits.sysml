package AnAgentStartsOnlyUnderItsLimits {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentStartsOnlyUnderItsLimits {
        doc /* The dispatcher shall start an agent only under a memory limit,
             * within the declared concurrency and when the active scopes are
             * known. */
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-agents-are-bounded-by-few-fixed-boundaries-not-least-privilege"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An agent without a limit can exhaust the machine of the founder."; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy anAgentStartsOnlyUnderItsLimits by toolchain;

    verification def test_an_agent_starts_only_under_its_limits_memory_limit {
        subject tools : Toolchain;
        objective { verify anAgentStartsOnlyUnderItsLimits; }
    }

    verification def test_an_agent_starts_only_under_its_limits_limits_declared {
        subject tools : Toolchain;
        objective { verify anAgentStartsOnlyUnderItsLimits; }
    }

    verification def test_an_agent_starts_only_under_its_limits_concurrency {
        subject tools : Toolchain;
        objective { verify anAgentStartsOnlyUnderItsLimits; }
    }

    verification def test_an_agent_starts_only_under_its_limits_scopes_unknown {
        subject tools : Toolchain;
        objective { verify anAgentStartsOnlyUnderItsLimits; }
    }
}
