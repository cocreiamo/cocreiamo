package AnAgentKeepsNoPrivateMemoryOfWhatItLearns {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentKeepsNoPrivateMemoryOfWhatItLearns {
        doc /* An agent shall keep no private memory of what it learns: it records it in a rule of a skill, a role or a template, or in a learning record. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-11-29-an-agent-keeps-no-private-memory"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "What one agent knows alone is lost to every other agent and to the next session."; status = RequirementStatus::proposed; }
        frame AgentsGetUnambiguousInstructions::agentsGetUnambiguousInstructions;
        subject tools : Toolchain;
    }

    satisfy anAgentKeepsNoPrivateMemoryOfWhatItLearns by toolchain;

    verification def test_an_agent_keeps_no_private_memory_of_what_it_learns {
        subject tools : Toolchain;
        objective { verify anAgentKeepsNoPrivateMemoryOfWhatItLearns; }
    }
}
