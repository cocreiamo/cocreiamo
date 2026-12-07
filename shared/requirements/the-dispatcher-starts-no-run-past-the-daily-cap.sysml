package TheDispatcherStartsNoRunPastTheDailyCap {
    private import Shared::*;
    private import Traceability::*;

    requirement theDispatcherStartsNoRunPastTheDailyCap {
        doc /* The dispatcher shall start no run after the number of runs
             * started in the day has reached the brake held by this
             * requirement. */
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A brake against a runaway, not a quota: spend across runs is bounded where it is counted, at the dispatcher."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
        // Starting figure approved by the founder on 2026-12-06 (decision A10), kept in one file and revised on measurements after two weeks; no measurement and no other evidence yet. A run is one start of an author, a fixer or a judge; the day is the UTC day.
        attribute maxRunsPerDay : ScalarValues::Integer = 50;
    }

    satisfy theDispatcherStartsNoRunPastTheDailyCap by toolchain;

    verification def test_the_dispatcher_starts_no_run_past_the_daily_cap {
        subject tools : Toolchain;
        objective { verify theDispatcherStartsNoRunPastTheDailyCap; }
    }
}
