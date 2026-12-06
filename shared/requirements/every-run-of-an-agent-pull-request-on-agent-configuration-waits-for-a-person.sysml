package EveryRunOfAnAgentPullRequestOnAgentConfigurationWaitsForAPerson {
    private import Shared::*;
    private import Traceability::*;

    requirement everyRunOfAnAgentPullRequestOnAgentConfigurationWaitsForAPerson {
        doc /* A pull request of an agent that changes a path of agent
             * configuration shall start none of its workflow runs before a
             * person approves the run. */
        frame SelfModification::selfModification;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-agents-are-bounded-by-few-fixed-boundaries-not-least-privilege"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An agent must not run a changed workflow with the rights of the repository before a person has read it."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute agentPushesAgainAfterApproval : ScalarValues::Boolean;
        attribute newApprovalIsRequired : ScalarValues::Boolean;
        require constraint edgeAgentPushesAgainAfterApproval { agentPushesAgainAfterApproval implies newApprovalIsRequired }
        attribute personPushesToThePullRequest : ScalarValues::Boolean;
        attribute approvalByThatPersonIsRequired : ScalarValues::Boolean;
        require constraint edgePersonPushesToThePullRequest { personPushesToThePullRequest implies approvalByThatPersonIsRequired }
        attribute pullRequestChangesNoConfiguration : ScalarValues::Boolean;
        attribute noApprovalIsRequired : ScalarValues::Boolean;
        require constraint edgePullRequestChangesNoConfiguration { pullRequestChangesNoConfiguration implies noApprovalIsRequired }
    }

    satisfy everyRunOfAnAgentPullRequestOnAgentConfigurationWaitsForAPerson by toolchain;

    verification def test_every_run_of_an_agent_pull_request_on_agent_configuration_waits_for_a_person {
        subject tools : Toolchain;
        objective { verify everyRunOfAnAgentPullRequestOnAgentConfigurationWaitsForAPerson; }
    }
}
