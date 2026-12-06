package AnAgentStartsOnlyForAnAuthorOfTheOrganization {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentStartsOnlyForAnAuthorOfTheOrganization {
        doc /* A workflow that starts an agent from an event shall start it
             * only for an author whom the platform reports as a member of the
             * organization or as its automated account, and never for an event
             * of a fork. */
        frame UntrustedInstruction::untrustedInstruction;
        @FitnessFunction { trigger = Trigger::commit; }
        // The origin is the learning of 2026-12-06, which kind decision names only by its id; no decision of the founder yet (open question 9).
        @Source { kind = SourceKind::decision; decision = "2026-12-06-what-the-field-learned-running-coding-agents-in-ci"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An event of a stranger must never start an agent that holds the credential of the model service."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
    }

    satisfy anAgentStartsOnlyForAnAuthorOfTheOrganization by toolchain;

    verification def test_an_agent_starts_only_for_an_author_of_the_organization {
        subject tools : Toolchain;
        objective { verify anAgentStartsOnlyForAnAuthorOfTheOrganization; }
    }
}
