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
        @Characteristics { type = RequirementType::'constraint'; rationale = "A job that never ends holds a runner and the budget until a person notices."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Operating model of 2026-12-03: 60 to 90 minutes, two to three times the usual lead time of 30 minutes; 90 minutes is the upper end. Hosted runners.
        attribute maxJobSeconds : ISQ::DurationValue = 5400 [SI::s];
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute jobReachesItsTimeout : ScalarValues::Boolean;
        attribute runEndsAsAFailure : ScalarValues::Boolean;
        require constraint edgeJobReachesItsTimeout { jobReachesItsTimeout implies runEndsAsAFailure }
        attribute timeoutIsAboveTheLimit : ScalarValues::Boolean;
        attribute workflowIsRefused : ScalarValues::Boolean;
        require constraint edgeTimeoutIsAboveTheLimit { timeoutIsAboveTheLimit implies workflowIsRefused }
    }

    satisfy anAgentJobEndsAtItsTimeLimit by toolchain;

    verification def test_an_agent_job_ends_at_its_time_limit {
        subject tools : Toolchain;
        objective { verify anAgentJobEndsAtItsTimeLimit; }
    }
}
