package TheTokensOfTheEdgeProviderAreThreeAndNarrow {
    private import Shared::*;
    private import Traceability::*;

    requirement theTokensOfTheEdgeProviderAreThreeAndNarrow {
        doc /* The tokens of the edge provider of the platform shall be three: one that reads, one that applies resources and never creates or changes a token, and one that changes tokens and nothing else. */
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-identity-secrets-and-certificates"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The token that changes resources must not be able to widen itself."; status = RequirementStatus::proposed; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy theTokensOfTheEdgeProviderAreThreeAndNarrow by toolchain;

    verification def test_the_tokens_of_the_edge_provider_are_three_and_narrow {
        subject tools : Toolchain;
        objective { verify theTokensOfTheEdgeProviderAreThreeAndNarrow; }
    }
}
