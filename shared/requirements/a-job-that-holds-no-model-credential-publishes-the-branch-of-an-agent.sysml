package AJobThatHoldsNoModelCredentialPublishesTheBranchOfAnAgent {
    private import Shared::*;
    private import Traceability::*;

    requirement aJobThatHoldsNoModelCredentialPublishesTheBranchOfAnAgent {
        doc /* A job that holds no access to the model service shall push the
             * branch and open the pull request of an agent from the artifact
             * that the agent job uploaded, while the agent job pushes nothing. */
        frame StolenCredential::stolenCredential;
        frame SelfModification::selfModification;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::functional; rationale = "The job that reads untrusted text must hold no right to write to the repository."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy aJobThatHoldsNoModelCredentialPublishesTheBranchOfAnAgent by toolchain;

    verification def test_a_job_that_holds_no_model_credential_publishes_the_branch_of_an_agent {
        subject tools : Toolchain;
        objective { verify aJobThatHoldsNoModelCredentialPublishesTheBranchOfAnAgent; }
    }
}
