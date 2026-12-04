package TheRequiredCheckWaitsForEveryJob {
    private import Shared::*;
    private import Traceability::*;

    requirement theRequiredCheckWaitsForEveryJob {
        doc /* The required check of the monorepo shall wait for every other
             * job of the check workflow, and run even when one of them fails
             * or is skipped. */
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::decision; decision = "2026-11-28-hosted-first-verification"; }
        @Characteristics { type = RequirementType::quality; rationale = "A job that the required check does not wait for can fail and still let a change merge."; }
        subject tools : Toolchain;
    }

    satisfy theRequiredCheckWaitsForEveryJob by toolchain;

    verification def test_the_required_check_waits_for_every_job {
        subject tools : Toolchain;
        objective { verify theRequiredCheckWaitsForEveryJob; }
    }
}
