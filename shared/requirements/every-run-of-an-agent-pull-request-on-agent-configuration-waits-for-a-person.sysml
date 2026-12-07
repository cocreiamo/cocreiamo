package EveryRunOfAnAgentPullRequestOnAgentConfigurationWaitsForAPerson {
    private import Shared::*;
    private import Traceability::*;

    requirement everyRunOfAnAgentPullRequestOnAgentConfigurationWaitsForAPerson {
        doc /* A pull request of an agent that changes a path of agent
             * configuration shall start none of its workflow runs before a
             * person approves the run. */
        frame SelfModification::selfModification;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An agent must not run a changed workflow with the rights of the repository before a person has read it."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
        // Complements governancePathsChangeOnlyWithTheFoundersApproval, which holds the merge; this holds the run before the merge.
    }

    satisfy everyRunOfAnAgentPullRequestOnAgentConfigurationWaitsForAPerson by toolchain;

    verification def test_every_run_of_an_agent_pull_request_on_agent_configuration_waits_for_a_person {
        subject tools : Toolchain;
        objective { verify everyRunOfAnAgentPullRequestOnAgentConfigurationWaitsForAPerson; }
    }
}
