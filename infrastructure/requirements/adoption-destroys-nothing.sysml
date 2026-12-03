package AdoptionDestroysNothing {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R24'> adoptionDestroysNothing {
        @FitnessFunction { trigger = Trigger::review; }
        @Source { kind = SourceKind::adr; adr = "0009"; }
        doc /* Adopting an existing resource shall neither destroy nor
             * recreate it. */
        subject sys : System;
    }

    satisfy adoptionDestroysNothing by infrastructure;

    verification def test_R24_adoption_destroys_nothing {
        subject sys : System;
        objective { verify adoptionDestroysNothing; }
    }
}
