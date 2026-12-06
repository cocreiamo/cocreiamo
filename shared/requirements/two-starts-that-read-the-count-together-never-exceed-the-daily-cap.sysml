package TwoStartsThatReadTheCountTogetherNeverExceedTheDailyCap {
    private import Shared::*;
    private import Traceability::*;

    requirement twoStartsThatReadTheCountTogetherNeverExceedTheDailyCap {
        doc /* The dispatcher shall serialise the reading and the increase of
             * the count of the day, so that the starts of the day never exceed
             * the cap of the requirement
             * theDispatcherStartsNoRunPastTheDailyCap. */
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        frame CollidingWork::collidingWork;
        @FitnessFunction { trigger = Trigger::commit; }
        // The origin is the learning of 2026-12-06, which kind decision names only by its id; no decision of the founder yet (open question 9).
        @Source { kind = SourceKind::decision; decision = "2026-12-06-what-the-field-learned-running-coding-agents-in-ci"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Two starts that read the count together would both take the last slot."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
    }

    satisfy twoStartsThatReadTheCountTogetherNeverExceedTheDailyCap by toolchain;

    verification def test_two_starts_that_read_the_count_together_never_exceed_the_daily_cap {
        subject tools : Toolchain;
        objective { verify twoStartsThatReadTheCountTogetherNeverExceedTheDailyCap; }
    }
}
