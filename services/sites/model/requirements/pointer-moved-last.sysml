package PointerMovedLast {
    private import Sites::*;
    private import Traceability::*;

    requirement pointerMovedLast {
        @FitnessFunction { trigger = Trigger::commit; }
        doc /* A publication shall upload every file of the new version
             * before it moves the pointer to the live version, so that a
             * visitor sees the old site whole or the new site whole. */
        @Source { kind = SourceKind::adr; adr = "0001"; }
        subject publisher : Publisher;
    }

    satisfy pointerMovedLast by sites.publisher;

    verification def test_pointer_moved_last {
        subject publisher : Publisher;
        objective { verify pointerMovedLast; }
    }
}
