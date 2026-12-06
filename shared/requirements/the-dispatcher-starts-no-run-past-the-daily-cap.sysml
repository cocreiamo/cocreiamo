package TheDispatcherStartsNoRunPastTheDailyCap {
    private import Shared::*;
    private import Traceability::*;

    requirement theDispatcherStartsNoRunPastTheDailyCap {
        doc /* The dispatcher shall start no run after the number of runs
             * started in the day has reached the cap held by this requirement. */
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-agents-are-bounded-by-few-fixed-boundaries-not-least-privilege"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Spend across runs is bounded where it is counted, at the dispatcher, because a single run cannot see it."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Proposal of 2026-12-06 for the founder's review; no measurement yet, the figure is set by the founder's answer. A run is one start of an author, a fixer or a judge; the day is the UTC day.
        attribute maxRunsPerDay : ScalarValues::Integer = 50;
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute capIsReached : ScalarValues::Boolean;
        attribute recordsStayOpenAndWait : ScalarValues::Boolean;
        require constraint edgeCapIsReached { capIsReached implies recordsStayOpenAndWait }
        attribute twoStartsRaceForTheLastSlot : ScalarValues::Boolean;
        attribute onlyOneStarts : ScalarValues::Boolean;
        require constraint edgeTwoStartsRaceForTheLastSlot { twoStartsRaceForTheLastSlot implies onlyOneStarts }
        attribute dayBoundaryPasses : ScalarValues::Boolean;
        attribute countStartsAgain : ScalarValues::Boolean;
        require constraint edgeDayBoundaryPasses { dayBoundaryPasses implies countStartsAgain }
        attribute counterIsUnreadable : ScalarValues::Boolean;
        attribute noRunStarts : ScalarValues::Boolean;
        require constraint edgeCounterIsUnreadable { counterIsUnreadable implies noRunStarts }
    }

    satisfy theDispatcherStartsNoRunPastTheDailyCap by toolchain;

    verification def test_the_dispatcher_starts_no_run_past_the_daily_cap {
        subject tools : Toolchain;
        objective { verify theDispatcherStartsNoRunPastTheDailyCap; }
    }
}
