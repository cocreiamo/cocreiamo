package AJobThatHoldsNoModelKeyPublishesTheBranchOfAnAgent {
    private import Shared::*;
    private import Traceability::*;

    requirement aJobThatHoldsNoModelKeyPublishesTheBranchOfAnAgent {
        doc /* A job that holds no model key shall push the branch and open the
             * pull request of an agent from the artifact that the agent job
             * uploaded, while the agent job pushes nothing. */
        frame StolenCredential::stolenCredential;
        frame SelfModification::selfModification;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-agents-are-bounded-by-few-fixed-boundaries-not-least-privilege"; }
        @Characteristics { type = RequirementType::functional; rationale = "The job that reads untrusted text must hold no right to write to the repository."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute publisherFailsAfterTheAgentSucceeded : ScalarValues::Boolean;
        attribute noPartialPullRequestRemains : ScalarValues::Boolean;
        require constraint edgePublisherFailsAfterTheAgentSucceeded { publisherFailsAfterTheAgentSucceeded implies noPartialPullRequestRemains }
        attribute publisherKilledBetweenPushAndOpen : ScalarValues::Boolean;
        attribute nextRunAdoptsOrRemovesTheBranch : ScalarValues::Boolean;
        require constraint edgePublisherKilledBetweenPushAndOpen { publisherKilledBetweenPushAndOpen implies nextRunAdoptsOrRemovesTheBranch }
        attribute artifactHoldsAWorkflowFileOrASymbolicLink : ScalarValues::Boolean;
        attribute publisherRefusesTheArtifact : ScalarValues::Boolean;
        require constraint edgeArtifactHoldsAWorkflowFileOrASymbolicLink { artifactHoldsAWorkflowFileOrASymbolicLink implies publisherRefusesTheArtifact }
        attribute artifactIsEmpty : ScalarValues::Boolean;
        attribute runEndsWithAFailureRecord : ScalarValues::Boolean;
        require constraint edgeArtifactIsEmpty { artifactIsEmpty implies runEndsWithAFailureRecord }
    }

    satisfy aJobThatHoldsNoModelKeyPublishesTheBranchOfAnAgent by toolchain;

    verification def test_a_job_that_holds_no_model_key_publishes_the_branch_of_an_agent {
        subject tools : Toolchain;
        objective { verify aJobThatHoldsNoModelKeyPublishesTheBranchOfAnAgent; }
    }
}
