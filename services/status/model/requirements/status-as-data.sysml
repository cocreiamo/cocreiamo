package StatusAsData {
    private import Status::*;
    private import Traceability::*;

    requirement statusAsData {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* What the page shows shall also be answered as data that any origin
             * may read. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject monitor : Monitor;
    }

    satisfy statusAsData by status.monitor;

    verification def test_status_as_data {
        subject monitor : Monitor;
        objective { verify statusAsData; }
    }
}
