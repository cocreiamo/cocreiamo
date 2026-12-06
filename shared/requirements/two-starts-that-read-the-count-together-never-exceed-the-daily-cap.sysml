package TwoStartsThatReadTheCountTogetherNeverExceedTheDailyCap {
    private import Shared::*;
    private import Traceability::*;

    requirement twoStartsThatReadTheCountTogetherNeverExceedTheDailyCap {
        doc /* The dispatcher shall serialise the reading and the increase of
             * the count of the day, so that the starts of the day never exceed
             * the brake of the requirement
             * theDispatcherStartsNoRunPastTheDailyCap. */
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        frame CollidingWork::collidingWork;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Two starts that read the count together would both take the last slot."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy twoStartsThatReadTheCountTogetherNeverExceedTheDailyCap by toolchain;

    verification def test_two_starts_that_read_the_count_together_never_exceed_the_daily_cap {
        subject tools : Toolchain;
        objective { verify twoStartsThatReadTheCountTogetherNeverExceedTheDailyCap; }
    }
}
