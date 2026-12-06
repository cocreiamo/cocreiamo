package AnAgentReadsTheDefaultBeforeAnActionWhoseReversibilityDependsOnIt {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentReadsTheDefaultBeforeAnActionWhoseReversibilityDependsOnIt {
        doc /* An agent shall read the default setting of the platform before any action whose reversibility depends on that default. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-one-way-doors"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Packages were created public by a default of the organization while the agent had said private."; status = RequirementStatus::proposed; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy anAgentReadsTheDefaultBeforeAnActionWhoseReversibilityDependsOnIt by toolchain;

    verification def test_an_agent_reads_the_default_before_an_action_whose_reversibility_depends_on_it {
        subject tools : Toolchain;
        objective { verify anAgentReadsTheDefaultBeforeAnActionWhoseReversibilityDependsOnIt; }
    }
}
