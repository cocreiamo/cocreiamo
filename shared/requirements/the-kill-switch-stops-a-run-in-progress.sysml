package TheKillSwitchStopsARunInProgress {
    private import Shared::*;
    private import Traceability::*;
    private import ISQ::*;
    private import SI::*;

    requirement theKillSwitchStopsARunInProgress {
        doc /* When the kill-switch variable is cleared, the dispatcher shall
             * end every agent run in progress within the time held by this
             * requirement. */
        frame UnstoppableAgent::unstoppableAgent;
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::decision; decision = "2026-12-03-the-shape-of-the-work-is-reasoned-backward-from-600-pull-requests-a-day"; }
        @Characteristics { type = RequirementType::functional; rationale = "A stop that waits for the next start does not stop the run that is spending now."; status = RequirementStatus::proposed; }
        subject tools : Toolchain;
        // Proposal of 2026-12-06 for the founder's review; no measurement yet, the figure is set by the founder's answer. Measured from the change of the variable to the end of the last run, on hosted runners.
        attribute maxSecondsToStopAfterTheKillSwitch : ISQ::DurationValue = 300 [SI::s];
        // Edge cases, each a situation that implies a behaviour (review file of the requirements of the factory).
        attribute switchClearedMidRun : ScalarValues::Boolean;
        attribute runEndsWithinTheLimit : ScalarValues::Boolean;
        require constraint edgeSwitchClearedMidRun { switchClearedMidRun implies runEndsWithinTheLimit }
        attribute switchClearedBetweenAgentAndPublisher : ScalarValues::Boolean;
        attribute publisherDoesNotRun : ScalarValues::Boolean;
        require constraint edgeSwitchClearedBetweenAgentAndPublisher { switchClearedBetweenAgentAndPublisher implies publisherDoesNotRun }
        attribute switchIsSetAgain : ScalarValues::Boolean;
        attribute stoppedRunsAreNotResumed : ScalarValues::Boolean;
        require constraint edgeSwitchIsSetAgain { switchIsSetAgain implies stoppedRunsAreNotResumed }
        attribute variableCannotBeRead : ScalarValues::Boolean;
        attribute runDoesNotStart : ScalarValues::Boolean;
        require constraint edgeVariableCannotBeRead { variableCannotBeRead implies runDoesNotStart }
    }

    satisfy theKillSwitchStopsARunInProgress by toolchain;

    verification def test_the_kill_switch_stops_a_run_in_progress {
        subject tools : Toolchain;
        objective { verify theKillSwitchStopsARunInProgress; }
    }
}
