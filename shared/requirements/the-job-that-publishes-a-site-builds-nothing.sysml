package TheJobThatPublishesASiteBuildsNothing {
    private import Shared::*;
    private import Traceability::*;

    requirement theJobThatPublishesASiteBuildsNothing {
        doc /* The job that publishes a site shall take the artifact that the
             * checking job uploaded and build nothing. */
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-hosted-first-verification"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "What is published must be the build that was tested, never a second build."; }
        frame OnlyWhatPassedTheChecksIsReleased::onlyWhatPassedTheChecksIsReleased;
        subject tools : Toolchain;
    }

    satisfy theJobThatPublishesASiteBuildsNothing by toolchain;

    verification def test_the_job_that_publishes_a_site_builds_nothing {
        subject tools : Toolchain;
        objective { verify theJobThatPublishesASiteBuildsNothing; }
    }
}
