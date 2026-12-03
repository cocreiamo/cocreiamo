package DriftReported {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R29'> driftReported {
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::adr; adr = "0010"; }
        doc /* At least once a day every unit shall be compared with the
             * real resources, and a difference shall be reported to the
             * maintainer without showing any value of a resource. */
        subject pipe : Pipeline;
    }

    satisfy driftReported by infrastructure.pipeline;

    verification def test_drift_reported {
        subject sys : System;
        objective { verify driftReported; }
    }
}
