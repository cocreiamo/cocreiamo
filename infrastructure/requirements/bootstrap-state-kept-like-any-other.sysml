package BootstrapStateKeptLikeAnyOther {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R8'> bootstrapStateKeptLikeAnyOther {
        @FitnessFunction { trigger = Trigger::promotion; }
        @Source { kind = SourceKind::adr; adr = "0009"; }
        doc /* After the bootstrap, the state of the bootstrap shall be
             * kept in the state store like the state of any other
             * unit. */
        subject sys : System;
    }

    satisfy bootstrapStateKeptLikeAnyOther by infrastructure;

    verification def test_R8_bootstrap_state_kept_like_any_other {
        subject sys : System;
        objective { verify bootstrapStateKeptLikeAnyOther; }
    }
}
