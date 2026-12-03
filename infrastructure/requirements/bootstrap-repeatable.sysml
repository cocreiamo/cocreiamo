package BootstrapRepeatable {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R7'> bootstrapRepeatable {
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::adr; adr = "0009"; }
        doc /* Everything the pipeline needs in order to run shall be
             * described in the repository and created by one documented
             * procedure. Running that procedure again on a system that
             * is already bootstrapped shall change nothing. */
        subject sys : System;
    }

    satisfy bootstrapRepeatable by infrastructure;

    verification def test_R7_bootstrap_repeatable {
        subject sys : System;
        objective { verify bootstrapRepeatable; }
    }
}
