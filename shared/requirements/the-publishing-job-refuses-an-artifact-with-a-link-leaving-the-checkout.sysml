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
        // The origin is the learning of 2026-12-06, which kind decision names only by its id; no decision of the founder yet (open question 9).
        @Source { kind = SourceKind::decision; decision = "2026-12-06-what-the-field-learned-running-coding-agents-in-ci"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A link in the artifact can make the publishing job, which holds the right to push, read or write a file it must not."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
    }

    satisfy thePublishingJobRefusesAnArtifactWithALinkLeavingTheCheckout by toolchain;

    verification def test_the_publishing_job_refuses_an_artifact_with_a_link_leaving_the_checkout {
        subject tools : Toolchain;
        objective { verify thePublishingJobRefusesAnArtifactWithALinkLeavingTheCheckout; }
    }
}
