package AnAgentRunEndsAtItsTurnLimit {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentRunEndsAtItsTurnLimit {
        doc /* The configuration of every agent run shall bound its turns by
             * the limit held by this requirement. */
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A run without a turn limit can loop on a failing step until its time is gone."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
        // Starting figure approved by the founder on 2026-12-06 (decision A10), kept in one file and revised on measurements after two weeks; no measurement and no other evidence yet. It counts the turns of the model in one run.
        attribute maxTurnsPerRun : ScalarValues::Integer = 60;
    }

    satisfy anAgentRunEndsAtItsTurnLimit by toolchain;

    verification def test_an_agent_run_ends_at_its_turn_limit {
        subject tools : Toolchain;
        objective { verify anAgentRunEndsAtItsTurnLimit; }
    }
}
