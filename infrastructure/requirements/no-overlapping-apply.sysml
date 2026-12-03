package NoOverlappingApply {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R28'> noOverlappingApply {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0004"; }
        @Source { kind = SourceKind::adr; adr = "0007"; }
        doc /* Two applies that touch the same unit shall never run at
             * the same time. */
        subject pipe : Pipeline;
    }

    satisfy noOverlappingApply by infrastructure.pipeline;

    verification def test_no_overlapping_apply {
        subject sys : System;
        objective { verify noOverlappingApply; }
    }
}
