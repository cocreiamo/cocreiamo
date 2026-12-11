package AWorkflowThatChecksAPullRequestHoldsNoSecret {
    private import Shared::*;
    private import Traceability::*;

    requirement aWorkflowThatChecksAPullRequestHoldsNoSecret {
        doc /* A job that a pull request can start shall hold no secret, no
             * environment and no credential in its checkout, unless its condition
             * is the one a pull request from a fork cannot satisfy: the head
             * repository is this repository, or the event is the merge queue. The
             * check admits that condition exactly as the facts write it; a
             * condition written otherwise, even if equivalent, fails and is
             * rewritten as the facts write it. */
        frame StolenCredential::stolenCredential;
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-12-11-the-plan-enters-its-environment-only-from-this-repository"; }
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
