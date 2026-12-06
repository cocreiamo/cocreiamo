package AJobThatHoldsNoModelCredentialPublishesTheBranchOfAnAgent {
    private import Shared::*;
    private import Traceability::*;

    requirement aJobThatHoldsNoModelCredentialPublishesTheBranchOfAnAgent {
        doc /* A job that holds no credential of the model service shall push
             * the branch and open the pull request of an agent from the
             * artifact that the agent job uploaded, while the agent job pushes
             * nothing. */
        frame StolenCredential::stolenCredential;
        frame SelfModification::selfModification;
        @FitnessFunction { trigger = Trigger::commit; }
        // The origin is the learning of 2026-12-06, which kind decision names only by its id; no decision of the founder yet (open question 9).
        @Source { kind = SourceKind::decision; decision = "2026-12-06-what-the-field-learned-running-coding-agents-in-ci"; }
        @Characteristics { type = RequirementType::functional; rationale = "The job that reads untrusted text must hold no right to write to the repository."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
    }

    satisfy aJobThatHoldsNoModelCredentialPublishesTheBranchOfAnAgent by toolchain;

    verification def test_a_job_that_holds_no_model_credential_publishes_the_branch_of_an_agent {
        subject tools : Toolchain;
        objective { verify aJobThatHoldsNoModelCredentialPublishesTheBranchOfAnAgent; }
    }
}
