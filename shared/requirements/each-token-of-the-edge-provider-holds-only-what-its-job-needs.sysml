package EachTokenOfTheEdgeProviderHoldsOnlyWhatItsJobNeeds {
    private import Shared::*;
    private import Traceability::*;

    requirement eachTokenOfTheEdgeProviderHoldsOnlyWhatItsJobNeeds {
        doc /* Each token of the edge provider of the platform shall hold only the permissions that its job needs, the token that applies resources holding none that creates or changes a token. */
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-identity-secrets-and-certificates"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The token that changes resources must not be able to widen itself."; status = RequirementStatus::proposed; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy eachTokenOfTheEdgeProviderHoldsOnlyWhatItsJobNeeds by toolchain;

    verification def test_each_token_of_the_edge_provider_holds_only_what_its_job_needs {
        subject tools : Toolchain;
        objective { verify eachTokenOfTheEdgeProviderHoldsOnlyWhatItsJobNeeds; }
    }
}
