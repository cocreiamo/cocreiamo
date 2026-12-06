package AnAgentStartsOnlyForAnAuthorOfTheOrganization {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentStartsOnlyForAnAuthorOfTheOrganization {
        doc /* A workflow that starts an agent from an event shall start it
             * only when the author association of the event is owner, member
             * or collaborator, or the actor is an App of the organization. */
        frame UntrustedInstruction::untrustedInstruction;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-nothing-is-trusted-on-a-tag-a-branch-can-write"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An event of a stranger must never start an agent that holds a model key."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute eventComesFromAFork : ScalarValues::Boolean;
        attribute noAgentStarts : ScalarValues::Boolean;
        require constraint edgeEventComesFromAFork { eventComesFromAFork implies noAgentStarts }
        attribute authorAssociationIsMissing : ScalarValues::Boolean;
        require constraint edgeAuthorAssociationIsMissing { authorAssociationIsMissing implies noAgentStarts }
        attribute commentMentionsTheBot : ScalarValues::Boolean;
        require constraint edgeCommentMentionsTheBot { commentMentionsTheBot implies noAgentStarts }
    }

    satisfy anAgentStartsOnlyForAnAuthorOfTheOrganization by toolchain;

    verification def test_an_agent_starts_only_for_an_author_of_the_organization {
        subject tools : Toolchain;
        objective { verify anAgentStartsOnlyForAnAuthorOfTheOrganization; }
    }
}
