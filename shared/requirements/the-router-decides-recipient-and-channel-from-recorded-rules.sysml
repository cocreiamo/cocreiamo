package TheRouterDecidesRecipientAndChannelFromRecordedRules {
    private import Shared::*;
    private import Traceability::*;

    requirement theRouterDecidesRecipientAndChannelFromRecordedRules {
        doc /* The router of the organization shall decide the recipient and the channel of each message from routing rules that are recorded and versioned, by a fixed procedure that calls no model. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-simplification-of-the-agent-system"; }
        @Characteristics { type = RequirementType::functional; rationale = "Routing that rests on a model or on unrecorded rules cannot be predicted or reviewed."; status = RequirementStatus::proposed; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Router;
    }

    satisfy theRouterDecidesRecipientAndChannelFromRecordedRules by router;

    verification def test_the_router_decides_recipient_and_channel_from_recorded_rules {
        subject tools : Router;
        objective { verify theRouterDecidesRecipientAndChannelFromRecordedRules; }
    }
}
