package PageLoadsNothingFromElsewhere {
    private import Status::*;
    private import Traceability::*;

    requirement pageLoadsNothingFromElsewhere {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* The page shall run no script, load nothing from another origin and
             * refuse to be framed, and shall follow the light or dark preference
             * of the reader. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject monitor : Monitor;
    }

    satisfy pageLoadsNothingFromElsewhere by status.monitor;

    verification def test_page_loads_nothing_from_elsewhere {
        subject monitor : Monitor;
        objective { verify pageLoadsNothingFromElsewhere; }
    }
}
