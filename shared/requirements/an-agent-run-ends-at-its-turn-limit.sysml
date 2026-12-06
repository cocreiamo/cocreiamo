package AnAgentRunEndsAtItsTurnLimit {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentRunEndsAtItsTurnLimit {
        doc /* The configuration of every agent run shall bound its turns by
             * the limit held by this requirement. */
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        @FitnessFunction { trigger = Trigger::commit; }
        // The origin is the learning of 2026-12-06, which kind decision names only by its id; no decision of the founder yet (open question 9).
        @Source { kind = SourceKind::decision; decision = "2026-12-06-what-the-field-learned-running-coding-agents-in-ci"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A run without a turn limit can loop on a failing step until its time is gone."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Proposal awaiting the founder's answer (open question 2); no measurement and no evidence yet, the figure is a starting value. It counts the turns of the model in one run.
        attribute maxTurnsPerRun : ScalarValues::Integer = 60;
    }

    satisfy anAgentRunEndsAtItsTurnLimit by toolchain;

    verification def test_an_agent_run_ends_at_its_turn_limit {
        subject tools : Toolchain;
        objective { verify anAgentRunEndsAtItsTurnLimit; }
    }
}
