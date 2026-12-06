package TheRequiredCheckFailsOnAFailedOrCancelledJob {
    private import Shared::*;
    private import Traceability::*;

    requirement theRequiredCheckFailsOnAFailedOrCancelledJob {
        doc /* The required check of the monorepo shall fail when a job that
             * ran failed or was cancelled, wait for every other job and pass
             * for a folder that the change did not touch. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-hosted-first-verification"; }
        @Characteristics { type = RequirementType::quality; rationale = "A required check that waits for no job, or passes a red one, lets a broken change merge."; }
        frame ChecksSayAtOnceWhatIsBroken::checksSayAtOnceWhatIsBroken;
        subject tools : Toolchain;
    }

    satisfy theRequiredCheckFailsOnAFailedOrCancelledJob by toolchain;

    verification def test_the_required_check_fails_on_a_failed_or_cancelled_job {
        subject tools : Toolchain;
        objective { verify theRequiredCheckFailsOnAFailedOrCancelledJob; }
    }
}
