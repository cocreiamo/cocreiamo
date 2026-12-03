package ConfigurationChecked {
    private import Status::*;
    private import Traceability::*;

    requirement configurationChecked {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* A configuration shall be refused, with the reason in plain words
             * and nothing stored, unless it holds at most a name of up to eighty
             * characters, one to twenty distinct paths of the site of up to two
             * hundred characters, and an expected status between 100 and 599. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject monitor : Monitor;
    }

    satisfy configurationChecked by status.monitor;

    verification def test_configuration_checked {
        subject monitor : Monitor;
        objective { verify configurationChecked; }
    }
}
