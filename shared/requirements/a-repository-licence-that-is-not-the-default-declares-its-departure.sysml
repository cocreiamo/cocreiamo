package ARepositoryLicenceThatIsNotTheDefaultDeclaresItsDeparture {
    private import Shared::*;
    private import Traceability::*;

    requirement aRepositoryLicenceThatIsNotTheDefaultDeclaresItsDeparture {
        doc /* The licence check shall fail a repository whose licence declaration names a licence other than AGPL-3.0-or-later and carries no declaration of the departure. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-10-the-default-licence-is-agpl-or-later"; }
        @Characteristics { type = RequirementType::functional; rationale = "Nobody chooses a licence by habit: a departure from the default is stated."; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy aRepositoryLicenceThatIsNotTheDefaultDeclaresItsDeparture by toolchain;

    verification def test_a_repository_licence_that_is_not_the_default_declares_its_departure {
        subject tools : Toolchain;
        objective { verify aRepositoryLicenceThatIsNotTheDefaultDeclaresItsDeparture; }
    }
}
