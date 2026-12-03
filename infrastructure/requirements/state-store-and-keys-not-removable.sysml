package StateStoreAndKeysNotRemovable {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R12'> stateStoreAndKeysNotRemovable {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0004"; }
        @Source { kind = SourceKind::adr; adr = "0009"; }
        doc /* A change applied by the pipeline shall not be able to
             * remove the state store, a key of the key service or the
             * project that holds them. */
        subject sys : System;
    }

    satisfy stateStoreAndKeysNotRemovable by infrastructure;

    verification def test_state_store_and_keys_not_removable {
        subject sys : System;
        objective { verify stateStoreAndKeysNotRemovable; }
    }
}
