package AdoptionLeavesNoDifference {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R22'> adoptionLeavesNoDifference {
        @FitnessFunction { trigger = Trigger::runtime; }
        @Source { kind = SourceKind::adr; adr = "0009"; }
        doc /* When a platform has been adopted, a plan of every unit
             * that describes it shall report no difference. */
        subject sys : System;
    }

    satisfy adoptionLeavesNoDifference by infrastructure;

    verification def test_R22_adoption_leaves_no_difference {
        subject sys : System;
        objective { verify adoptionLeavesNoDifference; }
    }
}
