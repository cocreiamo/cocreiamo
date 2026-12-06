package EveryJobHasTimeout {
    private import Shared::*;
    private import Traceability::*;

    requirement everyJobHasTimeout {
        doc /* Every job that does not call a reusable workflow shall
             * declare a timeout in minutes. */
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-workflow-security-checks"; }
        @Characteristics { type = RequirementType::quality; rationale = "A job without a timeout can hold a runner for hours."; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        subject tools : Toolchain;
    }

    satisfy everyJobHasTimeout by toolchain;

    verification def test_every_job_has_timeout {
        subject tools : Toolchain;
        objective { verify everyJobHasTimeout; }
    }
}
