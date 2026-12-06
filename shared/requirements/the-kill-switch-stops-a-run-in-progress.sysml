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
        // The origin is the learning of 2026-12-06, which kind decision names only by its id; no decision of the founder yet (open question 9).
        @Source { kind = SourceKind::decision; decision = "2026-12-06-what-the-field-learned-running-coding-agents-in-ci"; }
        @Characteristics { type = RequirementType::functional; rationale = "A stop that waits for the next start does not stop the run that is spending now."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Proposal awaiting the founder's answer (open question 2); no measurement and no evidence yet, the figure is a starting value. Measured from the change of the variable to the end of the last run, on hosted runners.
        attribute maxSecondsToStopAfterTheKillSwitch : ISQ::DurationValue = 300 [SI::s];
    }

    satisfy theKillSwitchStopsARunInProgress by toolchain;

    verification def test_the_kill_switch_stops_a_run_in_progress {
        subject tools : Toolchain;
        objective { verify theKillSwitchStopsARunInProgress; }
    }
}
