package ChangeOfStateRecorded {
    private import Status::*;
    private import Traceability::*;

    requirement changeOfStateRecorded {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* A check that finds an address in another state, or an address
             * never seen, shall record the new state, since when, and the change
             * with its status and reason. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject monitor : Monitor;
    }

    satisfy changeOfStateRecorded by status.monitor;

    verification def test_change_of_state_recorded {
        subject monitor : Monitor;
        objective { verify changeOfStateRecorded; }
    }
}
