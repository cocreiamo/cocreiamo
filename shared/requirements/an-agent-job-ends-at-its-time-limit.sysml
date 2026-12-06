package AnAgentJobEndsAtItsTimeLimit {
    private import Shared::*;
    private import Traceability::*;
    private import ISQ::*;
    private import SI::*;

    requirement anAgentJobEndsAtItsTimeLimit {
        doc /* Every job of an agent workflow shall declare a timeout that does
             * not exceed the limit held by this requirement. */
        frame FounderCostsAreLowAndPredictable::founderCostsAreLowAndPredictable;
        frame UnstoppableAgent::unstoppableAgent;
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day"; }
        @Characteristics { type = RequirementType::'constraint'; rationale = "A job that never ends holds a runner and the budget until a person notices."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
        // Starting figure approved by the founder on 2026-12-06 (decision A10), kept in one file and revised on measurements after two weeks; no measurement and no other evidence yet. The operating model of 2026-12-03 names 60 to 90 minutes; 90 minutes is its upper end.
        attribute maxJobSeconds : ISQ::DurationValue = 5400 [SI::s];
    }

    satisfy anAgentJobEndsAtItsTimeLimit by toolchain;

    verification def test_an_agent_job_ends_at_its_time_limit {
        subject tools : Toolchain;
        objective { verify anAgentJobEndsAtItsTimeLimit; }
    }
}
