package ThePublishingJobRefusesAnArtifactWithALinkLeavingTheCheckout {
    private import Shared::*;
    private import Traceability::*;

    requirement thePublishingJobRefusesAnArtifactWithALinkLeavingTheCheckout {
        doc /* The job that publishes the branch of an agent shall refuse an
             * artifact that holds a link whose target lies outside the
             * checkout. */
        frame StolenCredential::stolenCredential;
        frame SelfModification::selfModification;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A link in the artifact can make the publishing job, which holds the right to push, read or write a file it must not."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy thePublishingJobRefusesAnArtifactWithALinkLeavingTheCheckout by toolchain;

    verification def test_the_publishing_job_refuses_an_artifact_with_a_link_leaving_the_checkout {
        subject tools : Toolchain;
        objective { verify thePublishingJobRefusesAnArtifactWithALinkLeavingTheCheckout; }
    }
}
