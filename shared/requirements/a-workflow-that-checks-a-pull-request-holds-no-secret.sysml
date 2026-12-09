package AWorkflowThatChecksAPullRequestHoldsNoSecret {
    private import Shared::*;
    private import Traceability::*;

    requirement aWorkflowThatChecksAPullRequestHoldsNoSecret {
        doc /* A job that a pull request can start shall hold no secret, no
             * environment and no credential in its checkout. */
        frame StolenCredential::stolenCredential;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-workflow-security-checks"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A pull request from a fork runs the workflow, so what the job holds must be nothing worth taking."; priority = Priority::essential; stability = Stability::stable; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        frame SecretsAndPipelinesCannotBeTaken::secretsAndPipelinesCannotBeTaken;
        subject tools : Toolchain;
    }

    satisfy aWorkflowThatChecksAPullRequestHoldsNoSecret by toolchain;

    verification def test_a_workflow_that_checks_a_pull_request_holds_no_secret {
        subject tools : Toolchain;
        objective { verify aWorkflowThatChecksAPullRequestHoldsNoSecret; }
    }
}
