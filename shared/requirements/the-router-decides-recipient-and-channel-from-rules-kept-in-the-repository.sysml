package TheRouterDecidesRecipientAndChannelFromRulesKeptInTheRepository {
    private import Shared::*;
    private import Traceability::*;

    requirement theRouterDecidesRecipientAndChannelFromRulesKeptInTheRepository {
        doc /* The router of the organization shall decide the recipient and the channel of each message deterministically, without a model, from routing rules kept in the repository, with people and channels held in the secret store. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-simplification-of-the-agent-system"; }
        @Characteristics { type = RequirementType::functional; rationale = "Routing that rests on a model or on names in the repository cannot be predicted or kept private."; status = RequirementStatus::proposed; }
        frame FounderKnowsTheStateWithoutAsking::founderKnowsTheStateWithoutAsking;
        subject tools : Toolchain;
    }

    satisfy theRouterDecidesRecipientAndChannelFromRulesKeptInTheRepository by toolchain;

    verification def test_the_router_decides_recipient_and_channel_from_rules_kept_in_the_repository {
        subject tools : Toolchain;
        objective { verify theRouterDecidesRecipientAndChannelFromRulesKeptInTheRepository; }
    }
}
