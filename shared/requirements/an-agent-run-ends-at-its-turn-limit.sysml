package AnAgentRunEndsAtItsTurnLimit {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentRunEndsAtItsTurnLimit {
        doc /* The configuration of every agent run shall bound its turns by
             * the limit held by this requirement. */
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A run without a turn limit can loop on a failing step until its time is gone."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Proposal of 2026-12-06 for the founder's review; no measurement yet, the figure is set by the founder's answer. It counts turns of the model, for an author run on a Sonnet-class model.
        attribute maxTurnsPerRun : ScalarValues::Integer = 60;
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute limitIsMissing : ScalarValues::Boolean;
        attribute runDoesNotStart : ScalarValues::Boolean;
        require constraint edgeLimitIsMissing { limitIsMissing implies runDoesNotStart }
        attribute limitIsReachedMidway : ScalarValues::Boolean;
        attribute runEndsAsAFailureWithItsTranscript : ScalarValues::Boolean;
        require constraint edgeLimitIsReachedMidway { limitIsReachedMidway implies runEndsAsAFailureWithItsTranscript }
    }

    satisfy anAgentRunEndsAtItsTurnLimit by toolchain;

    verification def test_an_agent_run_ends_at_its_turn_limit {
        subject tools : Toolchain;
        objective { verify anAgentRunEndsAtItsTurnLimit; }
    }
}
