package TheDispatcherStartsNoRunWhenTheCountOfTheDayCannotBeRead {
    private import Shared::*;
    private import Traceability::*;

    requirement theDispatcherStartsNoRunWhenTheCountOfTheDayCannotBeRead {
        doc /* The dispatcher shall start no run when the count of the runs
             * started in the day cannot be read. */
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A cap that cannot be read is no cap, so an unreadable count must stop the starts."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
    }

    satisfy theDispatcherStartsNoRunWhenTheCountOfTheDayCannotBeRead by toolchain;

    verification def test_the_dispatcher_starts_no_run_when_the_count_of_the_day_cannot_be_read {
        subject tools : Toolchain;
        objective { verify theDispatcherStartsNoRunWhenTheCountOfTheDayCannotBeRead; }
    }
}
