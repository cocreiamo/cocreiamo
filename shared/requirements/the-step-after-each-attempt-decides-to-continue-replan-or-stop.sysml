package TheStepAfterEachAttemptDecidesToContinueReplanOrStop {
    private import Shared::*;
    private import Traceability::*;

    requirement theStepAfterEachAttemptDecidesToContinueReplanOrStop {
        doc /* After each attempt of a record, the planning step shall decide
             * to continue, to replan or to stop, and write the decision in the
             * Log of the record. */
        frame CollidingWork::collidingWork;
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        frame UnstoppableAgent::unstoppableAgent;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::functional; rationale = "An attempt that ends with no decision leaves the next one to repeat it."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy theStepAfterEachAttemptDecidesToContinueReplanOrStop by toolchain;

    verification def test_the_step_after_each_attempt_decides_to_continue_replan_or_stop {
        subject tools : Toolchain;
        objective { verify theStepAfterEachAttemptDecidesToContinueReplanOrStop; }
    }
}
