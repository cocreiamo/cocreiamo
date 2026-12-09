package ARunTellsTheHeartbeatWhenItHasEnded {
    private import Status::*;
    private import Traceability::*;

    requirement aRunTellsTheHeartbeatWhenItHasEnded {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* A run of the schedule shall call the address of the heartbeat
             * once, after its checks are queued and its time is kept, and never
             * when the run failed; it shall call no other address than the
             * monitoring service's; and a heartbeat that cannot be reached, or
             * that is not set, shall not fail the run and shall leave a line in
             * the log. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject monitor : Monitor;
    }

    satisfy aRunTellsTheHeartbeatWhenItHasEnded by status.monitor;

    verification def test_a_run_tells_the_heartbeat_when_it_has_ended {
        subject monitor : Monitor;
        objective { verify aRunTellsTheHeartbeatWhenItHasEnded; }
    }

    verification def test_a_run_tells_the_heartbeat_when_it_has_ended_detects_violation {
        subject monitor : Monitor;
        objective { verify aRunTellsTheHeartbeatWhenItHasEnded; }
    }
}
