package ARecordIsPlannedByAFreshContextStepBeforeWorkStarts {
    private import Shared::*;
    private import Traceability::*;

    requirement aRecordIsPlannedByAFreshContextStepBeforeWorkStarts {
        doc /* The dispatcher shall start, before the author works on a record,
             * a planning step with fresh context that reads the record and
             * writes a plan of steps, files, verification and stop conditions. */
        frame CollidingWork::collidingWork;
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::functional; rationale = "A plan with stop conditions written before the work tells the work when to stop and what to check."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy aRecordIsPlannedByAFreshContextStepBeforeWorkStarts by toolchain;

    verification def test_a_record_is_planned_by_a_fresh_context_step_before_work_starts {
        subject tools : Toolchain;
        objective { verify aRecordIsPlannedByAFreshContextStepBeforeWorkStarts; }
    }
}
