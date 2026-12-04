package ChecksSentByHundreds {
    private import Status::*;
    private import Traceability::*;

    requirement checksSentByHundreds {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The addresses to check shall be sent in messages of at most one
             * hundred each, so that the work grows by messages and not by the
             * length of one, and only the runs of the last day shall be kept. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject monitor : Monitor;
    }

    satisfy checksSentByHundreds by status.monitor;

    verification def test_checks_sent_by_hundreds {
        subject monitor : Monitor;
        objective { verify checksSentByHundreds; }
    }

    verification def test_a_run_is_forgotten_after_exactly_a_day {
        subject monitor : Monitor;
        objective { verify checksSentByHundreds; }
    }
}
