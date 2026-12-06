package AnAgentNeverRunsForAnotherAgentACommandThatAgentWasDenied {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentNeverRunsForAnotherAgentACommandThatAgentWasDenied {
        doc /* An agent shall never run, for another agent, a command that the other agent was denied. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-hooks-guard-the-agents-commands"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A refusal that another agent can have carried out is no refusal."; status = RequirementStatus::proposed; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy anAgentNeverRunsForAnotherAgentACommandThatAgentWasDenied by toolchain;

    verification def test_an_agent_never_runs_for_another_agent_a_command_that_agent_was_denied {
        subject tools : Toolchain;
        objective { verify anAgentNeverRunsForAnotherAgentACommandThatAgentWasDenied; }
    }
}
