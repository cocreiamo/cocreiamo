package AFederationProviderAdmitsOnlyTheRepositoriesOfTheOrganization {
    private import Shared::*;
    private import Traceability::*;

    requirement aFederationProviderAdmitsOnlyTheRepositoriesOfTheOrganization {
        doc /* A workload identity provider that accepts the job tokens of the code host shall carry an attribute condition that admits only the repositories of the organization. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-identity-secrets-and-certificates"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The issuer of the tokens names the whole service, so without a condition any repository could ask."; status = RequirementStatus::proposed; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy aFederationProviderAdmitsOnlyTheRepositoriesOfTheOrganization by toolchain;

    verification def test_a_federation_provider_admits_only_the_repositories_of_the_organization {
        subject tools : Toolchain;
        objective { verify aFederationProviderAdmitsOnlyTheRepositoriesOfTheOrganization; }
    }
}
