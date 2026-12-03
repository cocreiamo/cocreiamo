package DeadlinesWatched {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R36'> deadlinesWatched {
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::adr; adr = "0020"; }
        doc /* Every deadline that no platform reminds of (a renewal, an
             * expiry) shall be declared in one register, and the
             * maintainer shall be told at least 30 days before each. */
        subject pipe : Pipeline;
    }

    satisfy deadlinesWatched by infrastructure.pipeline;

    verification def test_R36_deadlines_watched {
        subject sys : System;
        objective { verify deadlinesWatched; }
    }
}
