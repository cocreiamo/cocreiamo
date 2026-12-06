package AnAutonomousAgentNeverChangesTheMechanismThatGovernsIt {
    private import Shared::*;
    private import Traceability::*;

    requirement anAutonomousAgentNeverChangesTheMechanismThatGovernsIt {
        doc /* An autonomous agent shall never change the mechanism that governs it, its workflows, skills, settings and hooks, and open a work item for the founder instead. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-agents-are-bounded-by-few-fixed-boundaries-not-least-privilege"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An agent that edits its own limits has no limits."; status = RequirementStatus::proposed; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy anAutonomousAgentNeverChangesTheMechanismThatGovernsIt by toolchain;

    verification def test_an_autonomous_agent_never_changes_the_mechanism_that_governs_it {
        subject tools : Toolchain;
        objective { verify anAutonomousAgentNeverChangesTheMechanismThatGovernsIt; }
    }
}
