package TheReusableWorkflowOfASiteNeverCancelsAStartedPublication {
    private import Shared::*;
    private import Traceability::*;

    requirement theReusableWorkflowOfASiteNeverCancelsAStartedPublication {
        doc /* The reusable workflow of a site shall never cancel a publication or a rollback that started and never run two of one site together. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-11-30-a-site-repository-holds-no-model-of-its-own"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A cancelled publication leaves a site half published."; status = RequirementStatus::proposed; }
        frame AgentsKnowWhatTheyMayDoAlone::agentsKnowWhatTheyMayDoAlone;
        subject tools : Toolchain;
    }

    satisfy theReusableWorkflowOfASiteNeverCancelsAStartedPublication by toolchain;

    verification def test_the_reusable_workflow_of_a_site_never_cancels_a_started_publication {
        subject tools : Toolchain;
        objective { verify theReusableWorkflowOfASiteNeverCancelsAStartedPublication; }
    }
}
