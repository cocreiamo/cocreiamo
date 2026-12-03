package ConfigurationStored {
    private import Status::*;
    private import Traceability::*;

    requirement configurationStored {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* An accepted configuration shall replace the one before, and what
             * it leaves out shall be the default, so that the next run checks
             * what it says. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject monitor : Monitor;
    }

    satisfy configurationStored by status.monitor;

    verification def test_configuration_stored {
        subject monitor : Monitor;
        objective { verify configurationStored; }
    }
}
