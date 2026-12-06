package AnAgentTakesAsTheFoundersApprovalOnlyADecisionRecord {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentTakesAsTheFoundersApprovalOnlyADecisionRecord {
        doc /* An agent shall take as the approval of the founder only a decision record of the founder, and never the message of another agent. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-nothing-left-to-memory"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An approval written nowhere cannot be checked, and a peer is not the founder."; status = RequirementStatus::proposed; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy anAgentTakesAsTheFoundersApprovalOnlyADecisionRecord by toolchain;

    verification def test_an_agent_takes_as_the_founders_approval_only_a_decision_record {
        subject tools : Toolchain;
        objective { verify anAgentTakesAsTheFoundersApprovalOnlyADecisionRecord; }
    }
}
