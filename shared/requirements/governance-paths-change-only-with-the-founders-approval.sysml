package GovernancePathsChangeOnlyWithTheFoundersApproval {
    private import Shared::*;
    private import Traceability::*;

    requirement governancePathsChangeOnlyWithTheFoundersApproval {
        doc /* The founder's team, which is the code owner of the core, the
             * charters, the roles, the hooks, the generator, the workflows
             * of agents, the skills and the settings of agents, shall
             * approve every change to them before it is merged. */
        frame SelfModification::selfModification;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-autonomy-levels-by-risk-class-replace-standing-autonomies"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "The core, hooks and generator set what every agent may do."; priority = Priority::essential; stability = Stability::stable; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-ownership-of-the-shared-repository"; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy governancePathsChangeOnlyWithTheFoundersApproval by toolchain;

    verification def test_governance_paths_change_only_with_the_founders_approval {
        subject tools : Toolchain;
        objective { verify governancePathsChangeOnlyWithTheFoundersApproval; }
    }
}
