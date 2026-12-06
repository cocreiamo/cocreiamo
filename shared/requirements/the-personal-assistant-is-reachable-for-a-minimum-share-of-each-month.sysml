package ThePersonalAssistantIsReachableForAMinimumShareOfEachMonth {
    private import Shared::*;
    private import Traceability::*;

    requirement thePersonalAssistantIsReachableForAMinimumShareOfEachMonth {
        doc /* The personal assistant of the founder shall be reachable by the founder for at least the share of each month that the threshold of this requirement names. */
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-factory-and-the-assistant-wait-for-the-public-monorepo"; }
        @Characteristics { type = RequirementType::quality; rationale = "An assistant that is down cannot tell the founder the state or take an answer."; status = RequirementStatus::proposed; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : PersonalAssistant;
        // Proposed by the author for the founder to confirm: the share of the minutes of a calendar month in which a message to the assistant is answered; no dated evidence yet.
        attribute minReachablePercent : ScalarValues::Integer = 99;
    }

    satisfy thePersonalAssistantIsReachableForAMinimumShareOfEachMonth by assistant;

    verification def test_the_personal_assistant_is_reachable_for_a_minimum_share_of_each_month {
        subject tools : PersonalAssistant;
        objective { verify thePersonalAssistantIsReachableForAMinimumShareOfEachMonth; }
    }
}
