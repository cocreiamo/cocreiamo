package MapOfThePlatformComplete {
    private import Infrastructure::*;
    private import Traceability::*;

    requirement <'R45'> mapOfThePlatformComplete {
        @FitnessFunction { trigger = Trigger::commit; }
        @Source { kind = SourceKind::adr; adr = "0020"; }
        doc /* One page shall show what the platform holds and what each
             * thing gives to another, drawn from a declaration; the
             * declaration shall be refused when it leaves out a unit, a
             * repository whose main branch is protected, or a
             * credential the pipeline hands over. */
        subject sys : System;
    }

    satisfy mapOfThePlatformComplete by infrastructure;

    verification def test_map_of_the_platform_complete {
        subject sys : System;
        objective { verify mapOfThePlatformComplete; }
    }
}
