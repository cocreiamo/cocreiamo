package AgentJobsReadKillSwitch {
    private import Shared::*;
    private import Traceability::*;

    requirement agentJobsReadKillSwitch {
        doc /* Every job of an agent workflow shall run only when the
             * kill-switch variable of the repository holds the declared
             * enabling value, so that an absent, empty or unreadable
             * variable stops the job and one change of the variable stops
             * every agent. */
        frame UnstoppableAgent::unstoppableAgent;
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day"; }
        @Characteristics { type = RequirementType::functional; rationale = "One variable must stop every agent at once."; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy agentJobsReadKillSwitch by toolchain;

    verification def test_agent_jobs_read_kill_switch {
        subject tools : Toolchain;
        objective { verify agentJobsReadKillSwitch; }
    }
}
