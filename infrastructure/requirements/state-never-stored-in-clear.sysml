package StateNeverStoredInClear {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R10'> stateNeverStoredInClear {
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::adr; adr = "0004"; }
        doc /* State files and saved plan files shall be encrypted before
             * they leave the machine that produces them. The state store
             * and the pipeline's artifacts shall never hold them in
             * clear. */
        subject sys : System;
    }

    satisfy stateNeverStoredInClear by infrastructure;

    verification def test_R10_state_never_stored_in_clear {
        subject sys : System;
        objective { verify stateNeverStoredInClear; }
    }
}
