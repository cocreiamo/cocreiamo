package TwoSpeedsMainAndMainGreen {
    private import Traceability::*;
    private import Structure::*;

    requirement twoSpeedsMainAndMainGreen {
        doc /* Fast checks shall guard the way to the main line, and the full suite
             * shall run once, at promotion to the verified line. */
        @Source { kind = SourceKind::decision; decision = "2026-12-03-main-and-main-green-at-two-speeds-autonomy-in-every-capability"; }
        subject organization : Organization;
    }

    verification def validate_two_speeds_main_and_main_green {
        subject organization : Organization;
        objective { verify twoSpeedsMainAndMainGreen; }
    }
}
