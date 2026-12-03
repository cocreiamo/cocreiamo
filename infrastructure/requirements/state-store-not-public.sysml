package StateStoreNotPublic {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R11'> stateStoreNotPublic {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0004"; }
        doc /* The state store shall refuse every request that is not
             * authenticated and authorized, and it shall not be possible
             * to make any of its content public. */
        subject store : StateStore;
    }

    satisfy stateStoreNotPublic by infrastructure.stateStore;

    verification def test_R11_state_store_not_public {
        subject sys : System;
        objective { verify stateStoreNotPublic; }
    }
}
