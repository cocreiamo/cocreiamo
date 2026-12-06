package TheDispatcherStartsNoRunWhenTheCountOfTheDayCannotBeRead {
    private import Shared::*;
    private import Traceability::*;

    requirement theDispatcherStartsNoRunWhenTheCountOfTheDayCannotBeRead {
        doc /* The dispatcher shall start no run when the count of the runs
             * started in the day cannot be read. */
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        @FitnessFunction { trigger = Trigger::commit; }
        // The origin is the learning of 2026-12-06, which kind decision names only by its id; no decision of the founder yet (open question 9).
        @Source { kind = SourceKind::decision; decision = "2026-12-06-what-the-field-learned-running-coding-agents-in-ci"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A cap that cannot be read is no cap, so an unreadable count must stop the starts."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
    }

    satisfy theDispatcherStartsNoRunWhenTheCountOfTheDayCannotBeRead by toolchain;

    verification def test_the_dispatcher_starts_no_run_when_the_count_of_the_day_cannot_be_read {
        subject tools : Toolchain;
        objective { verify theDispatcherStartsNoRunWhenTheCountOfTheDayCannotBeRead; }
    }
}
