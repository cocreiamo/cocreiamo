package AnAgentStartsOnlyOnAnEventOfTheDeclaredList {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentStartsOnlyOnAnEventOfTheDeclaredList {
        doc /* A workflow shall start an agent only on an event kind that the
             * factory policy lists, a list that holds no comment, issue or
             * review text. */
        frame UntrustedInstruction::untrustedInstruction;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-nothing-is-trusted-on-a-tag-a-branch-can-write"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Text written by anyone must never be the trigger of an agent."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute eventKindIsNotListed : ScalarValues::Boolean;
        attribute noAgentStarts : ScalarValues::Boolean;
        require constraint edgeEventKindIsNotListed { eventKindIsNotListed implies noAgentStarts }
        attribute listHoldsACommentKind : ScalarValues::Boolean;
        attribute workflowIsRefused : ScalarValues::Boolean;
        require constraint edgeListHoldsACommentKind { listHoldsACommentKind implies workflowIsRefused }
        attribute policyFileIsMissing : ScalarValues::Boolean;
        require constraint edgePolicyFileIsMissing { policyFileIsMissing implies noAgentStarts }
    }

    satisfy anAgentStartsOnlyOnAnEventOfTheDeclaredList by toolchain;

    verification def test_an_agent_starts_only_on_an_event_of_the_declared_list {
        subject tools : Toolchain;
        objective { verify anAgentStartsOnlyOnAnEventOfTheDeclaredList; }
    }
}
