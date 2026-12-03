package EveryGapRegistered {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R5'> everyGapRegistered {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0020"; }
        doc /* Every known gap of an adopted component shall be recorded
             * as a work record in work/, and every workaround in the
             * repository shall name its record. */
        subject tools : Toolchain;
    }

    satisfy everyGapRegistered by toolchain;

    verification def test_every_gap_registered {
        subject tools : Toolchain;
        objective { verify everyGapRegistered; }
    }
}
