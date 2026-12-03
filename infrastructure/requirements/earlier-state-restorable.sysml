package EarlierStateRestorable {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R31'> earlierStateRestorable {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0004"; }
        doc /* Any version of a state file written in the last 90 days
             * shall be restorable by a documented procedure. */
        subject store : StateStore;
    }

    satisfy earlierStateRestorable by infrastructure.stateStore;

    verification def test_R31_earlier_state_restorable {
        subject sys : System;
        objective { verify earlierStateRestorable; }
    }
}
