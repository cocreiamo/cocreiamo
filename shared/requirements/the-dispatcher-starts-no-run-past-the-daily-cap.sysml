package TheDispatcherStartsNoRunPastTheDailyCap {
    private import Shared::*;
    private import Traceability::*;

    requirement theDispatcherStartsNoRunPastTheDailyCap {
        doc /* The dispatcher shall start no run after the number of runs
             * started in the day has reached the cap held by this requirement. */
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        @FitnessFunction { trigger = Trigger::commit; }
        // The origin is the learning of 2026-12-06, which kind decision names only by its id; no decision of the founder yet (open question 9).
        @Source { kind = SourceKind::decision; decision = "2026-12-06-what-the-field-learned-running-coding-agents-in-ci"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Spend across runs is bounded where it is counted, at the dispatcher, because a single run cannot see it."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Proposal awaiting the founder's answer (open question 2); no measurement and no evidence yet, the figure is a starting value. A run is one start of an author, a fixer or a judge; the day is the UTC day.
        attribute maxRunsPerDay : ScalarValues::Integer = 50;
    }

    satisfy theDispatcherStartsNoRunPastTheDailyCap by toolchain;

    verification def test_the_dispatcher_starts_no_run_past_the_daily_cap {
        subject tools : Toolchain;
        objective { verify theDispatcherStartsNoRunPastTheDailyCap; }
    }
}
