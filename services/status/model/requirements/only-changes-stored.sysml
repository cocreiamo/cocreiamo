package OnlyChangesStored {
    private import Status::*;
    private import Traceability::*;

    requirement onlyChangesStored {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* A check that finds an address in the state it was already known in
             * shall write nothing. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject monitor : Monitor;
    }

    satisfy onlyChangesStored by status.monitor;

    verification def test_only_changes_stored {
        subject monitor : Monitor;
        objective { verify onlyChangesStored; }
    }
}
