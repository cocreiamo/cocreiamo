package TheKillSwitchStopsARunInProgress {
    private import Shared::*;
    private import Traceability::*;
    private import ISQ::*;
    private import SI::*;

    requirement theKillSwitchStopsARunInProgress {
        doc /* When the kill switch is cleared, the dispatcher shall end every
             * agent run in progress within the time held by this requirement
             * and leave its record stopped. */
        frame UnstoppableAgent::unstoppableAgent;
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-06-the-founders-answers-on-the-factory-the-requirements-and-the-platform"; }
        @Characteristics { type = RequirementType::functional; rationale = "A stop that waits for the next start does not stop the run that is spending now."; status = RequirementStatus::approved; }
        subject tools : Toolchain;
        // Starting figure approved by the founder on 2026-12-06 (decision A10), kept in one file and revised on measurements after two weeks; no measurement and no other evidence yet. Measured from the change of the variable to the end of the last run, on hosted runners.
        attribute maxSecondsToStopAfterTheKillSwitch : ISQ::DurationValue = 300 [SI::s];
    }

    satisfy theKillSwitchStopsARunInProgress by toolchain;

    verification def test_the_kill_switch_stops_a_run_in_progress {
        subject tools : Toolchain;
        objective { verify theKillSwitchStopsARunInProgress; }
    }
}
