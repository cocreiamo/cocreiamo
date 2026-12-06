package AnAgentJobHoldsOnlyItsModelCredentialAndAReadOnlyRepositoryCredential {
    private import Shared::*;
    private import Traceability::*;

    requirement anAgentJobHoldsOnlyItsModelCredentialAndAReadOnlyRepositoryCredential {
        doc /* The job of an agent workflow that runs a model shall hold the
             * credential of the model service and a read-only credential of
             * the repository, and no other credential or right to obtain one. */
        frame StolenCredential::stolenCredential;
        @FitnessFunction { trigger = Trigger::commit; }
        // The origin is the learning of 2026-12-06, which kind decision names only by its id; no decision of the founder yet (open question 9).
        @Source { kind = SourceKind::decision; decision = "2026-12-06-what-the-field-learned-running-coding-agents-in-ci"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "An agent that holds a right beyond the credential of the model service can use it when it is manipulated."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
    }

    satisfy anAgentJobHoldsOnlyItsModelCredentialAndAReadOnlyRepositoryCredential by toolchain;

    verification def test_an_agent_job_holds_only_its_model_credential_and_a_read_only_repository_credential {
        subject tools : Toolchain;
        objective { verify anAgentJobHoldsOnlyItsModelCredentialAndAReadOnlyRepositoryCredential; }
    }
}
