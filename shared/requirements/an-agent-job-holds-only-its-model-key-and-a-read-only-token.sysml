package AnAgentJobHoldsOnlyItsModelKeyAndAReadOnlyToken {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentJobHoldsOnlyItsModelKeyAndAReadOnlyToken {
        doc /* The job of an agent workflow that runs a model shall hold the
             * model key and a read-only repository token and no other
             * credential, permission to request an identity token, or key of
             * an App. */
        frame StolenCredential::stolenCredential;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-agents-are-bounded-by-few-fixed-boundaries-not-least-privilege"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An agent that holds a right beyond its model key can use it when it is manipulated."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute jobRequestsAnIdentityToken : ScalarValues::Boolean;
        attribute workflowIsRefused : ScalarValues::Boolean;
        require constraint edgeJobRequestsAnIdentityToken { jobRequestsAnIdentityToken implies workflowIsRefused }
        attribute jobReceivesAnotherSecret : ScalarValues::Boolean;
        require constraint edgeJobReceivesAnotherSecret { jobReceivesAnotherSecret implies workflowIsRefused }
        attribute repositoryTokenCanWrite : ScalarValues::Boolean;
        require constraint edgeRepositoryTokenCanWrite { repositoryTokenCanWrite implies workflowIsRefused }
        attribute modelKeyIsMissing : ScalarValues::Boolean;
        attribute runDoesNotStart : ScalarValues::Boolean;
        require constraint edgeModelKeyIsMissing { modelKeyIsMissing implies runDoesNotStart }
    }

    satisfy anAgentJobHoldsOnlyItsModelKeyAndAReadOnlyToken by toolchain;

    verification def test_an_agent_job_holds_only_its_model_key_and_a_read_only_token {
        subject tools : Toolchain;
        objective { verify anAgentJobHoldsOnlyItsModelKeyAndAReadOnlyToken; }
    }
}
