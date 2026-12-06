package TwoDispatchersNeverRunTogether {
    private import Shared::*;
    private import Traceability::*;

    requirement twoDispatchersNeverRunTogether {
        doc /* Two dispatchers shall never run at the same time on one cache. */
        frame CollidingWork::collidingWork;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-agents-are-bounded-by-few-fixed-boundaries-not-least-privilege"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "Two dispatchers would each start the agent of the same event."; }
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        subject tools : Toolchain;
    }

    satisfy twoDispatchersNeverRunTogether by toolchain;

    verification def test_two_dispatchers_never_run_together {
        subject tools : Toolchain;
        objective { verify twoDispatchersNeverRunTogether; }
    }
}
